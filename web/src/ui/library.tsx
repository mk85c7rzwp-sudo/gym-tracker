import { useMemo, useState } from 'preact/hooks'
import { defaultRest, defaultTracking, defaultWeightIncrement, definition } from '../domain/catalog'
import { withUnit } from '../domain/format'
import type { Equipment, Exercise, ExerciseFields, Movement, Muscle, Tracking } from '../domain/types'
import { EQUIPMENTS, EQUIPMENT_NAMES, MOVEMENTS, MOVEMENT_NAMES, MUSCLES, MUSCLE_NAMES, REST_DURATIONS, TRACKINGS, TRACKING_NAMES, WEIGHT_INCREMENTS, restLabel, usesWeight, weightIsAddedLoad } from '../domain/types'
import type { AppStore } from '../store/store'
import { Chip, Confirm, Sheet } from './components'
import { applyFilter, emptyFilter, FilterBar, groupByMuscle } from './picker'

/** Onglet Exercices. */
export function Library(props: { store: AppStore }) {
  const { store } = props
  const [filter, setFilter] = useState(emptyFilter())
  const [editing, setEditing] = useState<Exercise | null>(null)
  const [creating, setCreating] = useState(false)
  const [showHidden, setShowHidden] = useState(false)
  const all = useMemo(() => store.exercises, [store.state])
  const available = all.filter((x) => !x.hidden && !x.archived)
  const hidden = all.filter((x) => x.hidden || x.archived)
  const groups = groupByMuscle(applyFilter(available, filter))

  return (
    <div class="screen">
      <header class="topbar">
        <h1>Exercices</h1>
        <button type="button" class="link" disabled={hidden.length === 0} onClick={() => setShowHidden(true)}>Masqués ({hidden.length})</button>
      </header>
      <div class="scroll padded">
        <button type="button" class="button primary" onClick={() => setCreating(true)}>＋ Créer un exercice</button>
        <FilterBar filter={filter} onChange={setFilter} />
        <p class="muted small">{available.length} exercices disponibles</p>
        {groups.map((g) => (
          <>
            <p class="section-title">{MUSCLE_NAMES[g.muscle]}</p>
            {g.items.map((x) => (
              <button type="button" class="list-row" onClick={() => setEditing(x)}>
                <span class="grow">
                  <strong>{x.name} {!x.isBuiltIn && <span class="badge accent">Perso</span>}{x.isCustomized && <span class="badge record">Modifié</span>}</strong>
                  <small class="muted">{EQUIPMENT_NAMES[x.equipment]} · Repos {restLabel(x.restSeconds)}</small>
                </span>
                <span class="muted">›</span>
              </button>
            ))}
          </>
        ))}
        {groups.length === 0 && <p class="muted center">Aucun exercice ne correspond.</p>}
      </div>
      {(editing || creating) && (
        <ExerciseEditor store={store} exercise={editing ?? undefined} suggestedMuscle={filter.muscle} onClose={() => { setEditing(null); setCreating(false) }} />
      )}
      {showHidden && (
        <Sheet title="Masqués et archivés" onClose={() => setShowHidden(false)}>
          {hidden.map((x) => (
            <div class="list-row">
              <span class="grow"><strong>{x.name}</strong><small class="muted">{x.archived ? 'Archivé (présent dans l’historique)' : 'Masqué'}</small></span>
              <button type="button" class="button secondary small" onClick={() => (x.archived ? store.unarchive(x.id) : store.setHidden(x.id, false))}>{x.archived ? 'Restaurer' : 'Afficher'}</button>
            </div>
          ))}
          {hidden.length === 0 && <p class="muted">Aucun exercice masqué.</p>}
        </Sheet>
      )}
    </div>
  )
}

/** Création / modification : tout par pastilles, sauf le nom et les notes. */
export function ExerciseEditor(props: { store: AppStore; exercise?: Exercise; suggestedMuscle?: Muscle | null; onClose: () => void; onSaved?: (id: string) => void }) {
  const { store, exercise } = props
  const [name, setName] = useState(exercise?.name ?? '')
  const [notes, setNotes] = useState(exercise?.notes ?? '')
  const [primary, setPrimary] = useState<Muscle | null>(exercise?.primaryMuscle ?? props.suggestedMuscle ?? null)
  const [secondary, setSecondary] = useState<Muscle[]>(exercise?.secondaryMuscles ?? [])
  const [equipment, setEquipment] = useState<Equipment | null>(exercise?.equipment ?? null)
  const [movement, setMovement] = useState<Movement | null>(exercise?.movement ?? null)
  const [tracking, setTracking] = useState<Tracking>(exercise?.tracking ?? 'weightReps')
  const [unilateral, setUnilateral] = useState(exercise?.isUnilateral ?? false)
  const [rest, setRest] = useState(exercise?.restSeconds ?? 120)
  const [increment, setIncrement] = useState(exercise?.weightIncrement ?? 2.5)
  const [touched, setTouched] = useState({ rest: !!exercise, increment: !!exercise, tracking: !!exercise })
  const [confirm, setConfirm] = useState<'remove' | 'restore' | null>(null)
  const canSave = name.trim() !== '' && !!primary && !!equipment && !!movement

  // Tant que l'utilisateur ne les a pas choisis, repos, incrément et suivi suivent l'équipement et la catégorie.
  function smartDefaults(e: Equipment | null, m: Movement | null) {
    if (e && !touched.increment) setIncrement(defaultWeightIncrement(e))
    if (e && m) {
      if (!touched.rest) setRest(defaultRest(m, e))
      if (!touched.tracking) setTracking(defaultTracking(e, m))
    }
  }

  function save() {
    if (!canSave) return
    const fields: ExerciseFields = {
      name: name.trim(), aliases: exercise?.aliases ?? [], primaryMuscle: primary!, secondaryMuscles: secondary.filter((m) => m !== primary),
      equipment: equipment!, movement: movement!, tracking, isUnilateral: unilateral, restSeconds: rest, weightIncrement: increment,
      instructions: exercise?.instructions ?? '',
    }
    if (exercise) {
      store.updateExercise(exercise.id, fields, notes.trim())
      props.onSaved?.(exercise.id)
    } else {
      const id = store.createExercise(fields, notes.trim())
      props.onSaved?.(id)
    }
    props.onClose()
  }

  const outcome = exercise ? store.removalOutcome(exercise.id) : null
  return (
    <Sheet title={exercise ? 'Modifier l’exercice' : 'Créer un exercice'} onClose={props.onClose} full>
      <label class="field">
        <span class="section-title">Nom</span>
        <input type="text" value={name} placeholder="Ex. Développé couché" onInput={(e) => setName((e.target as HTMLInputElement).value)} />
      </label>
      {exercise?.instructions && <p class="card muted small">ℹ︎ {exercise.instructions}</p>}

      <p class="section-title">Muscle principal</p>
      <div class="chip-grid">{MUSCLES.map((m) => <Chip label={MUSCLE_NAMES[m]} selected={primary === m} onClick={() => { setPrimary(m); setSecondary((s) => s.filter((x) => x !== m)) }} />)}</div>

      <p class="section-title">Muscles secondaires <small class="muted">facultatif</small></p>
      <div class="chip-grid">{MUSCLES.filter((m) => m !== primary).map((m) => (
        <Chip label={MUSCLE_NAMES[m]} selected={secondary.includes(m)} onClick={() => setSecondary((s) => (s.includes(m) ? s.filter((x) => x !== m) : [...s, m]))} />
      ))}</div>

      <p class="section-title">Équipement</p>
      <div class="chip-grid">{EQUIPMENTS.map((e) => <Chip label={EQUIPMENT_NAMES[e]} selected={equipment === e} onClick={() => { setEquipment(e); smartDefaults(e, movement) }} />)}</div>

      <p class="section-title">Catégorie de mouvement</p>
      <div class="chip-grid">{MOVEMENTS.map((m) => <Chip label={MOVEMENT_NAMES[m]} selected={movement === m} onClick={() => { setMovement(m); smartDefaults(equipment, m) }} />)}</div>

      <p class="section-title">Exécution</p>
      <div class="chip-grid">
        <Chip label="Bilatéral" selected={!unilateral} onClick={() => setUnilateral(false)} />
        <Chip label="Unilatéral" selected={unilateral} onClick={() => setUnilateral(true)} />
      </div>

      <p class="section-title">Suivi des séries</p>
      <div class="chip-grid">{TRACKINGS.map((t) => <Chip label={TRACKING_NAMES[t]} selected={tracking === t} onClick={() => { setTracking(t); setTouched((x) => ({ ...x, tracking: true })) }} />)}</div>

      <p class="section-title">Temps de repos</p>
      <div class="chip-grid">{REST_DURATIONS.map((d) => <Chip label={restLabel(d)} selected={rest === d} onClick={() => { setRest(d); setTouched((x) => ({ ...x, rest: true })) }} />)}</div>

      {usesWeight(tracking) && (
        <>
          <p class="section-title">{weightIsAddedLoad(tracking) ? 'Incrément du lest' : 'Incrément de charge'}</p>
          <div class="chip-grid">{WEIGHT_INCREMENTS.map((i) => <Chip label={withUnit(i)} selected={increment === i} onClick={() => { setIncrement(i); setTouched((x) => ({ ...x, increment: true })) }} />)}</div>
        </>
      )}

      <label class="field">
        <span class="section-title">Notes <small class="muted">facultatif</small></span>
        <textarea rows={2} value={notes} placeholder="Réglages machine, prise, tempo…" onInput={(e) => setNotes((e.target as HTMLTextAreaElement).value)} />
      </label>

      <button type="button" class="button primary" disabled={!canSave} onClick={save}>✓ Enregistrer</button>

      {exercise && (
        <div class="stack">
          {exercise.isBuiltIn && exercise.isCustomized && <button type="button" class="button secondary" onClick={() => setConfirm('restore')}>↺ Restaurer les valeurs d’origine</button>}
          <button type="button" class="button secondary" onClick={() => { const id = store.duplicateExercise(exercise.id); if (id) props.onSaved?.(id); props.onClose() }}>⧉ Dupliquer</button>
          {!exercise.archived && <button type="button" class="button secondary" onClick={() => { store.setHidden(exercise.id, !exercise.hidden); props.onClose() }}>{exercise.hidden ? '👁 Afficher' : '🙈 Masquer'}</button>}
          {!exercise.isBuiltIn && !exercise.archived && <button type="button" class="button danger-outline" onClick={() => setConfirm('remove')}>🗑 Supprimer</button>}
        </div>
      )}

      {confirm === 'restore' && exercise && (
        <Confirm title="Restaurer les valeurs d’origine ?" message={`Les valeurs de la bibliothèque reviennent (${definition(exercise.id)?.name}). Tes notes sont conservées.`}
          onCancel={() => setConfirm(null)} actions={[{ label: 'Restaurer', danger: true, onClick: () => { store.restoreDefaults(exercise.id); props.onClose() } }]} />
      )}
      {confirm === 'remove' && exercise && (
        <Confirm
          title="Supprimer cet exercice ?"
          message={outcome === 'archived' ? 'Il figure dans ton historique : il sera archivé et tes séances passées resteront intactes.' : 'Il n’a jamais été utilisé : il sera supprimé définitivement.'}
          onCancel={() => setConfirm(null)}
          actions={[{ label: outcome === 'archived' ? 'Archiver' : 'Supprimer définitivement', danger: true, onClick: () => { store.removeExercise(exercise.id); props.onClose() } }]}
        />
      )}
    </Sheet>
  )
}
