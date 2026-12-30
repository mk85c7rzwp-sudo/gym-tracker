import { useMemo, useState } from 'preact/hooks'
import { dayMonth } from '../domain/format'
import { matchesSearch, searchRank } from '../domain/logic'
import type { Equipment, Exercise, Movement, Muscle } from '../domain/types'
import { EQUIPMENTS, EQUIPMENT_NAMES, MOVEMENTS, MOVEMENT_NAMES, MUSCLES, MUSCLE_NAMES } from '../domain/types'
import type { AppStore } from '../store/store'
import { Chip, Sheet } from './components'
import { ExerciseEditor } from './library'
import { MiniRest } from './workout'

export interface Filter {
  query: string
  muscle: Muscle | null
  equipment: Equipment | null
  movement: Movement | null
}

export const emptyFilter = (): Filter => ({ query: '', muscle: null, equipment: null, movement: null })

export function applyFilter(list: Exercise[], f: Filter): Exercise[] {
  const out = list.filter((x) =>
    (!f.muscle || x.primaryMuscle === f.muscle || x.secondaryMuscles.includes(f.muscle)) &&
    (!f.equipment || x.equipment === f.equipment) &&
    (!f.movement || x.movement === f.movement) &&
    (!f.query || matchesSearch(f.query, x.name, x.aliases)),
  )
  if (f.query) out.sort((a, b) => searchRank(f.query, a.name) - searchRank(f.query, b.name) || a.name.localeCompare(b.name, 'fr'))
  return out
}

export function groupByMuscle(list: Exercise[]) {
  return MUSCLES.map((m) => ({ muscle: m, items: list.filter((x) => x.primaryMuscle === m) })).filter((g) => g.items.length)
}

/** Recherche + puces de muscles + filtres équipement / catégorie. */
export function FilterBar(props: { filter: Filter; onChange: (f: Filter) => void }) {
  const f = props.filter
  const [open, setOpen] = useState(false)
  const refined = !!f.equipment || !!f.movement
  return (
    <div class="filter-bar">
      <input
        type="search"
        class="search"
        placeholder="Nom, alias anglais…"
        value={f.query}
        onInput={(e) => props.onChange({ ...f, query: (e.target as HTMLInputElement).value })}
        aria-label="Rechercher un exercice"
      />
      <div class="hscroll">
        <button type="button" class={`chip ${refined ? 'selected' : ''}`} onClick={() => setOpen(true)} aria-label="Filtrer par équipement ou catégorie">⚙︎ Filtres{refined ? ' •' : ''}</button>
        <Chip label="Tous" selected={!f.muscle} onClick={() => props.onChange({ ...f, muscle: null })} />
        {MUSCLES.map((m) => <Chip label={MUSCLE_NAMES[m]} selected={f.muscle === m} onClick={() => props.onChange({ ...f, muscle: f.muscle === m ? null : m })} />)}
      </div>
      {open && (
        <Sheet title="Filtres" onClose={() => setOpen(false)}>
          <p class="section-title">Équipement</p>
          <div class="chip-grid">
            <Chip label="Tout" selected={!f.equipment} onClick={() => props.onChange({ ...f, equipment: null })} />
            {EQUIPMENTS.map((e) => <Chip label={EQUIPMENT_NAMES[e]} selected={f.equipment === e} onClick={() => props.onChange({ ...f, equipment: f.equipment === e ? null : e })} />)}
          </div>
          <p class="section-title">Catégorie</p>
          <div class="chip-grid">
            <Chip label="Toute" selected={!f.movement} onClick={() => props.onChange({ ...f, movement: null })} />
            {MOVEMENTS.map((m) => <Chip label={MOVEMENT_NAMES[m]} selected={f.movement === m} onClick={() => props.onChange({ ...f, movement: f.movement === m ? null : m })} />)}
          </div>
          <button type="button" class="button primary" onClick={() => setOpen(false)}>Voir les exercices</button>
        </Sheet>
      )}
    </div>
  )
}

/** Choix d'un exercice pendant la séance : récents en premier, filtres, création. */
export function ExercisePicker(props: { store: AppStore; onClose: () => void }) {
  const { store } = props
  const [filter, setFilter] = useState(emptyFilter())
  const [creating, setCreating] = useState(false)
  const available = useMemo(() => store.exercises.filter((x) => !x.hidden && !x.archived), [store.state])
  const inSession = new Set(store.active?.entries.map((e) => e.exerciseId))
  const filtered = applyFilter(available, filter)
  const isFiltering = !!(filter.query || filter.muscle || filter.equipment || filter.movement)
  const recents = isFiltering ? [] : available
    .map((x) => ({ x, at: store.lastPerformedAt(x.id) }))
    .filter((r) => r.at !== null)
    .sort((a, b) => b.at! - a.at!)
    .slice(0, 8)

  const row = (x: Exercise) => (
    <button type="button" class="list-row" onClick={() => store.addExercise(x.id)}>
      <span class="grow">
        <strong>{x.name}</strong>
        <small class="muted">{EQUIPMENT_NAMES[x.equipment]}{store.lastPerformedAt(x.id) ? ` · Dernière fois ${dayMonth(store.lastPerformedAt(x.id)!)}` : ''}</small>
      </span>
      <span class={inSession.has(x.id) ? 'success' : 'accent'}>{inSession.has(x.id) ? '✓' : '＋'}</span>
    </button>
  )

  return (
    <Sheet title="Ajouter un exercice" onClose={props.onClose} full>
      <FilterBar filter={filter} onChange={setFilter} />
      <button type="button" class="list-row create" onClick={() => setCreating(true)}>＋ Créer un exercice</button>
      {recents.length > 0 && (
        <>
          <p class="section-title">Récents</p>
          {recents.map((r) => row(r.x))}
        </>
      )}
      {groupByMuscle(filtered).map((g) => (
        <>
          <p class="section-title">{MUSCLE_NAMES[g.muscle]}</p>
          {g.items.map(row)}
        </>
      ))}
      {filtered.length === 0 && <p class="muted center">Aucun exercice trouvé. Crée-le : il sera disponible pour toutes tes séances.</p>}
      <div class="sheet-mini-rest"><MiniRest store={store} /></div>
      {creating && (
        <ExerciseEditor
          store={store}
          suggestedMuscle={filter.muscle}
          onClose={() => setCreating(false)}
          onSaved={(id) => { setCreating(false); store.addExercise(id) }}
        />
      )}
    </Sheet>
  )
}
