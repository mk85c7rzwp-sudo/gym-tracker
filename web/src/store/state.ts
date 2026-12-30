import { CATALOG, definition } from '../domain/catalog'
import type { Exercise, ExerciseFields, Session } from '../domain/types'

/** Personnalisation d'un exercice intégré (seules les différences sont stockées). */
export interface Override {
  fields?: Partial<ExerciseFields>
  notes?: string
  hidden?: boolean
}

export interface CustomExercise extends ExerciseFields {
  id: string
  notes: string
  hidden: boolean
  archived: boolean
  createdAt: number
}

export interface Settings {
  rirEnabled: boolean
  keepScreenAwake: boolean
  sound: boolean
}

/** Tout ce qui est enregistré sur l'appareil. */
export interface AppState {
  schema: 1
  sessions: Session[]
  customExercises: CustomExercise[]
  overrides: Record<string, Override>
  settings: Settings
}

export const emptyState = (): AppState => ({
  schema: 1,
  sessions: [],
  customExercises: [],
  overrides: {},
  settings: { rirEnabled: true, keepScreenAwake: true, sound: true },
})

const FIELD_KEYS: (keyof ExerciseFields)[] = [
  'name', 'aliases', 'primaryMuscle', 'secondaryMuscles', 'equipment', 'movement', 'tracking', 'isUnilateral',
  'restSeconds', 'weightIncrement', 'instructions',
]

const same = (a: unknown, b: unknown) => JSON.stringify(a) === JSON.stringify(b)

/** Ne garde que les champs qui diffèrent de la définition d'origine. */
export function diffFields(base: ExerciseFields, fields: Partial<ExerciseFields>): Partial<ExerciseFields> {
  const out: Partial<ExerciseFields> = {}
  for (const k of FIELD_KEYS) {
    const v = fields[k]
    if (v === undefined) continue
    const a = k === 'secondaryMuscles' ? [...(v as string[])].sort() : v
    const b = k === 'secondaryMuscles' ? [...base.secondaryMuscles].sort() : base[k]
    if (!same(a, b)) (out as Record<string, unknown>)[k] = v
  }
  return out
}

/** Bibliothèque complète : intégrés (avec personnalisations) puis personnalisés. */
export function allExercises(state: AppState): Exercise[] {
  const builtIns = CATALOG.map((d): Exercise => {
    const o = state.overrides[d.id] ?? {}
    const fields = o.fields ?? {}
    return {
      ...d,
      ...fields,
      id: d.id,
      isBuiltIn: true,
      isCustomized: Object.keys(fields).length > 0,
      hidden: o.hidden ?? false,
      archived: false,
      notes: o.notes ?? '',
    }
  })
  const customs = state.customExercises.map((c): Exercise => ({ ...c, isBuiltIn: false, isCustomized: false }))
  return [...builtIns, ...customs]
}

export function findExercise(state: AppState, id: string): Exercise | undefined {
  const d = definition(id)
  if (d) {
    const o = state.overrides[id] ?? {}
    const fields = o.fields ?? {}
    return { ...d, ...fields, id, isBuiltIn: true, isCustomized: Object.keys(fields).length > 0, hidden: o.hidden ?? false, archived: false, notes: o.notes ?? '' }
  }
  const c = state.customExercises.find((e) => e.id === id)
  return c ? { ...c, isBuiltIn: false, isCustomized: false } : undefined
}

export const activeSession = (state: AppState) => state.sessions.find((s) => s.endedAt === null) ?? null
export const finishedSessions = (state: AppState) =>
  state.sessions.filter((s) => s.endedAt !== null).sort((a, b) => b.startedAt - a.startedAt)

/** Validation légère d'une sauvegarde importée. */
export function isAppState(value: unknown): value is AppState {
  const v = value as AppState
  return !!v && v.schema === 1 && Array.isArray(v.sessions) && Array.isArray(v.customExercises) && typeof v.overrides === 'object' && !!v.settings
}
