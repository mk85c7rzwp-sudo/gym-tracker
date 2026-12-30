import { useEffect, useRef, useState } from 'preact/hooks'
import * as F from '../domain/format'
import * as L from '../domain/logic'
import { rirApplicable, toggleRIR } from '../domain/rir'
import type { Entry, Tracking, WorkoutSet } from '../domain/types'
import { MUSCLE_NAMES, REST_DURATIONS, restLabel, setValues, usesDuration, usesReps, usesWeight, weightIsAddedLoad } from '../domain/types'
import { playRestEnd, unlockAudio, vibrate } from '../services/device'
import type { AppStore } from '../store/store'
import { Chip, Confirm, RIRSelector, Sheet, Stepper } from './components'
import { useNow } from './hooks'
import { ExercisePicker } from './picker'

// ─── Accueil ───────────────────────────────────────────────────────────────

export function StartScreen(props: { store: AppStore; onSettings: () => void }) {
  const { store } = props
  const recent = store.history.slice(0, 3)
  const today = new Intl.DateTimeFormat('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }).format(Date.now())
  return (
    <div class="screen">
      <header class="topbar">
        <h1>Séance</h1>
        <button type="button" class="icon-button" aria-label="Réglages" onClick={props.onSettings}>⚙︎</button>
      </header>
      <div class="scroll padded">
        <p class="eyebrow">{today.charAt(0).toUpperCase() + today.slice(1)}</p>
        <h2 class="title">Prêt à t'entraîner ?</h2>
        {recent.length === 0 ? (
          <div class="card">
            <strong>Ta première séance</strong>
            <p class="muted">Démarre une séance puis ajoute tes exercices au fur et à mesure. Tes performances seront mémorisées pour la prochaine fois.</p>
          </div>
        ) : (
          <>
            <p class="section-title">Dernières séances</p>
            {recent.map((s, i) => (
              <div class="card">
                <strong>{s.title}</strong>
                <p class="muted">{F.dayMonth(s.startedAt)} · {F.shortDuration(((s.endedAt ?? s.startedAt) - s.startedAt) / 1000)} · {F.volumeString(volume(s.entries))} · {s.entries.reduce((n, e) => n + e.sets.length, 0)} séries</p>
                {i === 0 && <button type="button" class="button secondary small" onClick={() => store.repeatSession(s.id)}>↻ Répéter cette séance</button>}
              </div>
            ))}
          </>
        )}
      </div>
      <div class="bottom-action">
        <button type="button" class="button primary big" onClick={() => { unlockAudio(); store.startSession() }}>▶ Démarrer une séance</button>
      </div>
    </div>
  )
}

export const volume = (entries: Entry[]) => entries.reduce((sum, e) => sum + e.sets.reduce((v, s) => v + s.reps * s.weight, 0), 0)

// ─── Séance en cours ───────────────────────────────────────────────────────

export function ActiveWorkout(props: { store: AppStore }) {
  const { store } = props
  const session = store.active!
  const entry = store.currentEntry
  const [confirmFinish, setConfirmFinish] = useState(false)
  const [emptyNotice, setEmptyNotice] = useState(false)
  const now = useNow(1000)
  useRestAlarm(store)

  return (
    <div class="screen">
      <header class="topbar">
        <span class="elapsed">⏱ {F.elapsed((now - session.startedAt) / 1000)}</span>
        <button type="button" class="link strong" onClick={() => setConfirmFinish(true)}>Terminer</button>
      </header>
      <div class="chips-bar" role="tablist" aria-label="Exercices de la séance">
        {session.entries.map((e) => (
          <button type="button" role="tab" aria-selected={e.id === entry?.id} class={`entry-chip ${e.id === entry?.id ? 'selected' : ''}`} onClick={() => store.selectEntry(e.id)}>
            {e.name}{e.sets.length > 0 && <span class="badge">{e.sets.length}</span>}
          </button>
        ))}
        <button type="button" class="entry-chip add" aria-label="Ajouter un exercice" onClick={() => store.setPickerOpen(true)}>＋</button>
      </div>

      {entry ? <ExerciseLog store={store} entry={entry} /> : (
        <div class="scroll padded center">
          <p class="title">Ajoute ton premier exercice</p>
          <button type="button" class="button primary big" onClick={() => store.setPickerOpen(true)}>＋ Ajouter un exercice</button>
        </div>
      )}

      {store.ui.celebration && (
        <div class="celebration" onClick={() => undefined}>
          🏆 <strong>Nouveau record !</strong> {store.ui.celebration.kinds.map((k) => L.RECORD_TITLES[k]).join(' · ')}
        </div>
      )}

      {store.ui.pickerOpen && <ExercisePicker store={store} onClose={() => store.setPickerOpen(false)} />}
      {confirmFinish && (
        <Confirm
          title="Terminer la séance ?"
          message="La séance sera archivée dans l'historique."
          onCancel={() => setConfirmFinish(false)}
          actions={[
            { label: 'Terminer la séance', onClick: () => { if (!store.finishSession()) setEmptyNotice(true) } },
            { label: 'Abandonner la séance', danger: true, onClick: () => store.discardSession() },
          ]}
        />
      )}
      {emptyNotice && <Confirm title="Séance vide" message="Aucune série validée : la séance n'a pas été enregistrée." actions={[]} onCancel={() => setEmptyNotice(false)} />}
    </div>
  )
}

/** Fin du repos au premier plan : son + vibration (Android), une seule fois par repos. */
function useRestAlarm(store: AppStore) {
  const rest = store.active?.rest ?? null
  const fired = useRef<number | null>(null)
  const now = useNow(250, !!rest && rest.pausedRemaining === null)
  useEffect(() => {
    if (!rest || rest.pausedRemaining !== null) return
    if (now >= rest.endsAt && fired.current !== rest.endsAt && now - rest.endsAt < 5000) {
      fired.current = rest.endsAt
      if (store.state.settings.sound) playRestEnd()
      vibrate([300, 150, 300, 150, 500])
    }
  }, [now, rest?.endsAt, rest?.pausedRemaining])
}

function ExerciseLog(props: { store: AppStore; entry: Entry }) {
  const { store, entry } = props
  const exercise = store.exercise(entry.exerciseId)
  const last = store.ui.lastPerformance
  const [editing, setEditing] = useState<WorkoutSet | null>(null)
  const [choosingRest, setChoosingRest] = useState(false)
  const [confirmRemove, setConfirmRemove] = useState(false)
  const next = store.nextEntry
  const muscles = exercise
    ? [MUSCLE_NAMES[exercise.primaryMuscle], exercise.secondaryMuscles.map((m) => MUSCLE_NAMES[m]).join(', ')].filter(Boolean).join(' · ')
    : MUSCLE_NAMES[entry.primaryMuscle]

  return (
    <>
      <div class="scroll log">
        <div class="log-header">
          <h2 class="exercise-name">{entry.name}</h2>
          <div class="row">
            {exercise && <button type="button" class="pill" onClick={() => setChoosingRest(true)}>⏱ {restLabel(exercise.restSeconds)} ▾</button>}
            <span class="accent small grow">{muscles}{exercise?.isUnilateral ? ' · ↔ par côté' : ''}</span>
          </div>
          {last && (
            <p class="last-line"><span class="muted">↺ {F.dayMonth(last.date)} :</span> {last.sets.map((s) => F.compact(s, last.tracking)).join(' · ')}</p>
          )}
          {exercise?.notes && <p class="muted small">📝 {exercise.notes}</p>}
        </div>

        <div class="sets">
          {entry.sets.map((s, i) => (
            <button type="button" class="set-row" onClick={() => setEditing(s)} aria-label={`Série ${i + 1} validée, ${F.components(setValues(s), entry.tracking).join(', ')}. Toucher pour modifier`}>
              <span class="check">✓</span>
              <span class="set-title">Série {i + 1}{store.previousSet(i + 1) && <small>préc. {F.compact(store.previousSet(i + 1)!, last!.tracking)}</small>}</span>
              <span class="set-values">{F.components(setValues(s), entry.tracking).join('  |  ')}</span>
            </button>
          ))}
          <div class="set-row ghost" aria-label={`Série ${store.nextSetNumber} en préparation`}>
            <span class="dot">◌</span>
            <span class="set-title accent">Série {store.nextSetNumber}<small>en préparation{store.previousSet(store.nextSetNumber) ? ` · préc. ${F.compact(store.previousSet(store.nextSetNumber)!, last!.tracking)}` : ''}</small></span>
            <span class="set-values">{store.draftSummary}</span>
          </div>
        </div>

        <button type="button" class="next-button" onClick={() => store.goToNextExercise()}>
          {next ? <>Exercice suivant : {next.name} <span>→</span></> : <>Ajouter un exercice <span>＋</span></>}
        </button>
        <button type="button" class="link danger small remove-entry" onClick={() => setConfirmRemove(true)}>Retirer cet exercice de la séance</button>
      </div>

      <ControlPanel store={store} entry={entry} onChooseRest={() => setChoosingRest(true)} />

      {editing && (
        <SetEditor
          store={store}
          entry={entry}
          set={editing}
          index={entry.sets.findIndex((s) => s.id === editing.id)}
          onClose={() => setEditing(null)}
        />
      )}
      {choosingRest && exercise && (
        <Sheet title={`Repos · ${exercise.name}`} onClose={() => setChoosingRest(false)}>
          <p class="muted small">Appliqué à toutes les séries de cet exercice et aux prochaines séances.</p>
          <div class="chip-grid">
            {REST_DURATIONS.map((d) => (
              <Chip label={restLabel(d)} selected={exercise.restSeconds === d} onClick={() => { store.setRestDuration(d); setChoosingRest(false) }} />
            ))}
          </div>
        </Sheet>
      )}
      {confirmRemove && (
        <Confirm title={`Retirer ${entry.name} ?`} message="Ses séries de cette séance seront supprimées." onCancel={() => setConfirmRemove(false)}
          actions={[{ label: 'Retirer', danger: true, onClick: () => store.removeEntry(entry.id) }]} />
      )}
    </>
  )
}

function ControlPanel(props: { store: AppStore; entry: Entry; onChooseRest: () => void }) {
  const { store, entry } = props
  const d = store.ui.draft
  const u = store.ui.undoable
  return (
    <div class="panel">
      {u && (
        <div class="undo-toast" role="status">
          <span>✓ Série {u.setNumber} enregistrée</span>
          <button type="button" class="link strong" onClick={() => store.undoLastValidation()}>Annuler</button>
        </div>
      )}
      <RestBar store={store} onChooseRest={props.onChooseRest} />
      <Steppers
        tracking={entry.tracking}
        values={d}
        onWeight={(dir, m) => store.stepWeight(dir, m)}
        onReps={(dir, m) => store.stepReps(dir * m)}
        onDuration={(dir, m) => store.stepDuration(dir, m)}
      />
      {store.rirShown && <RIRSelector value={d.rir} onTap={(v) => store.tapRIR(v)} />}
      <button
        type="button"
        class="button primary validate"
        disabled={!store.canValidate}
        onClick={() => { unlockAudio(); if (store.validateSet()) vibrate(20) }}
      >
        <span>✓ Valider série {store.nextSetNumber}</span>
        <small>{store.draftSummary}</small>
      </button>
    </div>
  )
}

export function Steppers(props: {
  tracking: Tracking
  values: { reps: number; weight: number; duration: number }
  onWeight: (dir: number, m: number) => void
  onReps: (dir: number, m: number) => void
  onDuration: (dir: number, m: number) => void
}) {
  const t = props.tracking
  return (
    <>
      {usesWeight(t) && <Stepper value={F.weightString(props.values.weight)} unit={weightIsAddedLoad(t) ? 'kg de lest' : 'kg'} onStep={props.onWeight} />}
      {usesReps(t) && <Stepper value={String(props.values.reps)} unit="reps" onStep={props.onReps} />}
      {usesDuration(t) && <Stepper value={F.clock(props.values.duration)} unit="durée" onStep={props.onDuration} />}
    </>
  )
}

/** Bandeau du repos : démarrage manuel, pause, recommencer, ±15 s, arrêt, dépassement. */
function RestBar(props: { store: AppStore; onChooseRest: () => void }) {
  const { store } = props
  const rest = store.active?.rest ?? null
  const now = useNow(250, !!rest)
  const press = useRef<ReturnType<typeof setTimeout> | null>(null)
  // Appui long n'importe où sur le bandeau : durée de repos de l'exercice.
  const longPress = {
    onPointerDown: () => { press.current = setTimeout(() => { press.current = null; props.onChooseRest() }, 600) },
    onPointerUp: () => { if (press.current) clearTimeout(press.current) },
    onPointerLeave: () => { if (press.current) clearTimeout(press.current) },
  }

  if (!rest) {
    if (store.ui.restPrompt) {
      return (
        <div class="rest-bar" {...longPress}>
          <button type="button" class="button primary rest-start" onClick={() => { unlockAudio(); store.startRest() }}>▶ Démarrer le repos · {restLabel(store.pendingRestDuration)}</button>
          <button type="button" class="round" aria-label="Masquer" onClick={() => store.dismissRestPrompt()}>✕</button>
        </div>
      )
    }
    return (
      <button type="button" class="rest-bar idle" {...longPress} onClick={() => { unlockAudio(); store.startRest() }}>
        <span>⏱ Repos {restLabel(store.restDuration)}</span>
        <span class="accent strong">▶ Démarrer</span>
      </button>
    )
  }

  if (rest.pausedRemaining === null && L.isFinished(rest, now)) {
    return (
      <div class="rest-bar overtime" {...longPress} role="timer">
        <div class="rest-text">
          <small>REPOS TERMINÉ</small>
          <span class="num big">{F.overtimeString(L.overtime(rest, now))}</span>
        </div>
        <button type="button" class="round" aria-label="Relancer le repos" onClick={() => store.restartRest()}>↺</button>
        <button type="button" class="round accent-bg" aria-label="Fermer" onClick={() => store.stopRest()}>✕</button>
      </div>
    )
  }

  const remaining = L.remaining(rest, now)
  const prog = L.progress(rest, now)
  const soon = remaining <= 10 && rest.pausedRemaining === null
  return (
    <div class={`rest-bar running ${soon ? 'soon' : ''}`} {...longPress} role="timer" style={{ '--progress': `${prog * 100}%` }}>
      <button type="button" class="ring" aria-label={rest.pausedRemaining !== null ? 'Reprendre le repos' : 'Mettre le repos en pause'} onClick={() => store.togglePauseRest()}>
        {rest.pausedRemaining !== null ? '▶' : '❚❚'}
      </button>
      <div class="rest-text">
        <small>{rest.pausedRemaining !== null ? 'EN PAUSE' : 'REPOS'}</small>
        <span class="num big">{F.clock(remaining)}</span>
      </div>
      <button type="button" class="round" aria-label="Retirer 15 secondes" onClick={() => store.addRest(-15)}>−15</button>
      <button type="button" class="round" aria-label="Ajouter 15 secondes" onClick={() => store.addRest(15)}>+15</button>
      <button type="button" class="round" aria-label="Recommencer le repos" onClick={() => store.restartRest()}>↺</button>
      <button type="button" class="round accent-bg" aria-label="Arrêter le repos" onClick={() => store.stopRest()}>✕</button>
    </div>
  )
}

/** Mini-chrono des autres onglets et de la liste d'exercices. */
export function MiniRest(props: { store: AppStore; onTap?: () => void }) {
  const rest = props.store.active?.rest ?? null
  const now = useNow(500, !!rest)
  if (!rest) return null
  const over = rest.pausedRemaining === null && L.isFinished(rest, now)
  return (
    <button type="button" class={`mini-rest ${over ? 'over' : ''}`} onClick={props.onTap}>
      {rest.pausedRemaining !== null ? '❚❚' : '⏱'} <span class="num">{over ? F.overtimeString(L.overtime(rest, now)) : F.clock(L.remaining(rest, now))}</span>
      <span class="muted">{over ? 'Repos terminé' : 'Repos'}</span>
    </button>
  )
}

function SetEditor(props: { store: AppStore; entry: Entry; set: WorkoutSet; index: number; onClose: () => void }) {
  const { store, entry, set } = props
  const ex = store.exercise(entry.exerciseId)
  const step = ex?.weightIncrement ?? 2.5
  const [v, setV] = useState({ reps: set.reps, weight: set.weight, duration: set.durationSeconds, rir: set.rir })
  const showRIR = store.state.settings.rirEnabled && rirApplicable(entry.tracking, entry.movement)
  const valid = !(usesReps(entry.tracking) && v.reps === 0) && !(usesDuration(entry.tracking) && v.duration === 0)
  return (
    <Sheet title={`Série ${props.index + 1}`} onClose={props.onClose}>
      <div class="editor-steppers">
        <Steppers
          tracking={entry.tracking}
          values={v}
          onWeight={(dir, m) => setV((x) => ({ ...x, weight: L.stepWeight(x.weight, step * m, dir) }))}
          onReps={(dir, m) => setV((x) => ({ ...x, reps: L.stepReps(x.reps, dir * m) }))}
          onDuration={(dir, m) => setV((x) => ({ ...x, duration: L.stepDuration(x.duration, L.durationStep(entry.movement) * m, dir) }))}
        />
        {showRIR && <RIRSelector value={v.rir} onTap={(r) => setV((x) => ({ ...x, rir: toggleRIR(x.rir, r) }))} />}
      </div>
      <div class="row gap">
        <button type="button" class="button danger-outline" onClick={() => { store.deleteSet(entry.id, set.id); props.onClose() }}>🗑 Supprimer</button>
        <button type="button" class="button primary grow" disabled={!valid} onClick={() => {
          store.updateSet(entry.id, set.id, { reps: v.reps, weight: v.weight, durationSeconds: v.duration, rir: showRIR ? v.rir : null })
          props.onClose()
        }}>✓ Enregistrer</button>
      </div>
    </Sheet>
  )
}
