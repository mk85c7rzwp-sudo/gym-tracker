import { beforeEach, describe, expect, it } from 'vitest'
import { memoryPersistence } from '../src/store/persistence'
import { AppStore } from '../src/store/store'

let clock = 1_800_000_000_000
let persistence: ReturnType<typeof memoryPersistence>
let store: AppStore

async function fresh() {
  persistence = memoryPersistence()
  store = new AppStore(persistence, () => clock)
  await store.load()
}

/** Nouvelle instance sur les mêmes données : équivaut à fermer puis rouvrir l'app. */
async function relaunch() {
  store = new AppStore(memoryPersistence(persistence.saved), () => clock)
  await store.load()
}

function validate() {
  clock += 1000
  return store.validateSet()
}

function startWith(id: string) {
  store.startSession()
  store.addExercise(id)
}

beforeEach(async () => {
  clock = 1_800_000_000_000
  await fresh()
})

describe('enchaînement des séries', () => {
  it('enregistre immédiatement et prépare la série suivante', () => {
    startWith('barbell-bench-press')
    expect(store.ui.pickerOpen).toBe(false)
    validate()
    expect(persistence.saved?.sessions[0].entries[0].sets).toHaveLength(1)
    expect(store.nextSetNumber).toBe(2)
  })

  it('reprend charge, répétitions et RIR, sans limite de séries', () => {
    startWith('barbell-bench-press')
    store.stepReps(-2)
    store.stepWeight(1, 4)
    store.tapRIR(2)
    validate()
    expect(store.ui.draft).toMatchObject({ reps: 8, weight: 30, rir: 2 })
    expect(store.draftSummary).toBe('30 kg × 8 · RIR 2')
    for (let i = 0; i < 5; i++) validate()
    expect(store.currentEntry?.sets.map((s) => s.rir)).toEqual([2, 2, 2, 2, 2, 2])
  })

  it('garde un RIR non renseigné à null, effaçable par un second tap', () => {
    startWith('barbell-bench-press')
    expect(store.ui.draft.rir).toBeNull()
    store.tapRIR(3)
    store.tapRIR(3)
    validate()
    expect(store.currentEntry?.sets[0].rir).toBeNull()
  })

  it('masque le RIR pour la durée et ne l’enregistre pas s’il est désactivé', () => {
    startWith('plank')
    expect(store.rirShown).toBe(false)
    store.discardSession()
    store.updateSettings({ rirEnabled: false })
    startWith('barbell-curl')
    store.tapRIR(1)
    validate()
    expect(store.currentEntry?.sets[0].rir).toBeNull()
  })

  it('ignore une double validation', () => {
    startWith('barbell-bench-press')
    clock += 1000
    store.validateSet()
    clock += 200
    store.validateSet()
    expect(store.currentEntry?.sets).toHaveLength(1)
    validate()
    expect(store.currentEntry?.sets).toHaveLength(2)
  })

  it('annule la dernière validation et remet ses valeurs', () => {
    startWith('barbell-bench-press')
    validate()
    store.stepWeight(1, 2)
    store.tapRIR(1)
    validate()
    expect(store.ui.undoable?.setNumber).toBe(2)
    store.undoLastValidation()
    expect(store.ui.undoable).toBeNull()
    expect(store.currentEntry?.sets).toHaveLength(1)
    expect(persistence.saved?.sessions[0].entries[0].sets).toHaveLength(1)
    expect(store.ui.draft).toMatchObject({ weight: 25, rir: 1 })
  })

  it('refuse une série vide', () => {
    startWith('barbell-curl')
    store.stepReps(-50)
    expect(store.canValidate).toBe(false)
    expect(validate()).toBe(false)
  })
})

describe('repos', () => {
  it('ne démarre pas à la validation', () => {
    startWith('barbell-bench-press')
    validate()
    expect(store.active?.rest).toBeNull()
    expect(store.ui.restPrompt).toBe(true)
  })

  it('démarre uniquement sur « Démarrer le repos », avec la durée de l’exercice', () => {
    startWith('barbell-bench-press')
    validate()
    store.startRest()
    expect(store.active?.rest?.duration).toBe(180)
    expect(store.ui.restPrompt).toBe(false)
    expect(persistence.saved?.sessions[0].rest).not.toBeNull()
    validate()
    expect(store.active?.rest).toBeNull()
  })

  it('enregistre la durée sur l’exercice et l’applique à toutes les séries et séances', () => {
    startWith('barbell-bench-press')
    store.setRestDuration(90)
    expect(store.exercise('barbell-bench-press')?.restSeconds).toBe(90)
    expect(store.exercise('barbell-bench-press')?.isCustomized).toBe(true)
    for (let i = 0; i < 3; i++) {
      validate()
      store.startRest()
      expect(store.active?.rest?.duration).toBe(90)
    }
    store.finishSession()
    startWith('barbell-bench-press')
    expect(store.restDuration).toBe(90)
  })

  it('±15 s ne change pas la durée enregistrée ; recommencer repart de la durée initiale', () => {
    startWith('barbell-bench-press')
    validate()
    store.startRest()
    store.addRest(15)
    store.addRest(15)
    store.addRest(-15)
    expect(store.active?.rest?.duration).toBe(195)
    expect(store.exercise('barbell-bench-press')?.restSeconds).toBe(180)
    clock += 30_000
    store.restartRest()
    expect(store.active?.rest?.duration).toBe(180)
  })

  it('pause, reprise, arrêt ; conservé quand on change d’exercice', () => {
    startWith('barbell-curl')
    store.addExercise('pull-up')
    store.selectEntry(store.active!.entries[0].id)
    validate()
    store.startRest()
    store.togglePauseRest()
    expect(store.active?.rest?.pausedRemaining).not.toBeNull()
    store.togglePauseRest()
    store.goToNextExercise()
    expect(store.currentEntry?.name).toBe('Tractions pronation')
    expect(store.active?.rest).not.toBeNull()
    store.stopRest()
    expect(store.active?.rest).toBeNull()
  })
})

describe('séance', () => {
  it('termine, titre et écarte les exercices vides', () => {
    startWith('barbell-bench-press')
    validate()
    store.addExercise('barbell-curl')
    expect(store.finishSession()).toBe(true)
    const s = store.history[0]
    expect(s.endedAt).not.toBeNull()
    expect(s.entries).toHaveLength(1)
    expect(s.title).toBe('Pectoraux')
    expect(store.active).toBeNull()
  })

  it('supprime une séance sans série', () => {
    store.startSession()
    expect(store.finishSession()).toBe(false)
    expect(store.state.sessions).toHaveLength(0)
  })

  it('reprend après une fermeture accidentelle', async () => {
    startWith('barbell-bench-press')
    store.addExercise('pull-up')
    store.selectEntry(store.active!.entries[0].id)
    validate()
    store.startRest()
    await relaunch()
    expect(store.active).not.toBeNull()
    expect(store.currentEntry?.name).toBe('Développé couché (barre)')
    expect(store.currentEntry?.sets).toHaveLength(1)
    expect(store.active?.rest).not.toBeNull()
  })

  it('affiche la dernière performance et la colonne « précédent »', () => {
    startWith('barbell-bench-press')
    store.tapRIR(2)
    validate()
    validate()
    store.finishSession()
    startWith('barbell-bench-press')
    expect(store.ui.lastPerformance?.sets).toHaveLength(2)
    expect(store.previousSet(1)).toMatchObject({ reps: 10, weight: 20, rir: 2 })
    expect(store.previousSet(3)).toBeNull()
    expect(store.ui.draft.rir).toBe(2)
  })

  it('répète une séance sans la modifier ni recopier ses séries', () => {
    startWith('barbell-bench-press')
    store.addExercise('pull-up')
    store.selectEntry(store.active!.entries[0].id)
    validate()
    validate()
    store.goToNextExercise()
    validate()
    store.finishSession()
    const source = store.history[0]
    const before = JSON.stringify(source)

    expect(store.repeatSession(source.id)).toBe(true)
    const copy = store.active!
    expect(copy.id).not.toBe(source.id)
    expect(copy.entries.map((e) => e.name)).toEqual(['Développé couché (barre)', 'Tractions pronation'])
    expect(copy.entries.every((e) => e.sets.length === 0)).toBe(true)
    expect(store.ui.lastPerformance?.sets).toHaveLength(2)
    expect(JSON.stringify(store.history[0])).toBe(before)
    expect(store.repeatSession(source.id)).toBe(false)
  })

  it('garde le nom de l’exercice figé dans l’historique', () => {
    startWith('barbell-bench-press')
    validate()
    store.finishSession()
    store.updateExercise('barbell-bench-press', { name: 'Mon développé' })
    expect(store.history[0].entries[0].name).toBe('Développé couché (barre)')
  })
})

describe('bibliothèque', () => {
  it('intégré : modifiable, restaurable, masqué au lieu d’être supprimé', () => {
    store.updateExercise('barbell-bench-press', { restSeconds: 120 }, 'Prise 81 cm')
    expect(store.exercise('barbell-bench-press')?.isCustomized).toBe(true)
    store.restoreDefaults('barbell-bench-press')
    const x = store.exercise('barbell-bench-press')!
    expect(x.isCustomized).toBe(false)
    expect(x.restSeconds).toBe(180)
    expect(x.notes).toBe('Prise 81 cm')
    expect(store.removeExercise('barbell-curl')).toBe('hidden')
    expect(store.exercise('barbell-curl')?.hidden).toBe(true)
  })

  it('personnalisé : supprimé s’il n’a jamais servi, archivé sinon', () => {
    const fields = { name: 'Perso', aliases: [], primaryMuscle: 'biceps' as const, secondaryMuscles: [], equipment: 'cable' as const, movement: 'elbowFlexion' as const, tracking: 'weightReps' as const, isUnilateral: false, restSeconds: 90, weightIncrement: 2.5, instructions: '' }
    const unused = store.createExercise(fields)
    expect(store.removeExercise(unused)).toBe('deleted')
    const used = store.createExercise(fields)
    startWith(used)
    validate()
    store.finishSession()
    expect(store.removeExercise(used)).toBe('archived')
    expect(store.history[0].entries[0].sets).toHaveLength(1)
  })

  it('duplique en exercice personnalisé', () => {
    const id = store.duplicateExercise('barbell-row')!
    expect(store.exercise(id)?.name).toBe('Rowing barre pronation (copie)')
    expect(store.exercise(id)?.isBuiltIn).toBe(false)
    expect(store.exercise(store.duplicateExercise('barbell-row')!)?.name).toBe('Rowing barre pronation (copie) 2')
  })

  it('exporte et réimporte une sauvegarde', async () => {
    startWith('barbell-bench-press')
    validate()
    store.finishSession()
    const backup = store.exportBackup()
    await fresh()
    expect(store.history).toHaveLength(0)
    expect(store.importBackup(backup)).toBe(true)
    expect(store.history).toHaveLength(1)
    expect(store.importBackup('pas du json')).toBe(false)
  })
})
