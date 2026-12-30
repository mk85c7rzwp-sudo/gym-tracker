// Domaine de GymTracker (port de GymCore). Identifiants stables, identiques à l'app iOS.

export const MUSCLES = [
  'chest', 'back', 'shoulders', 'biceps', 'triceps', 'forearms', 'traps', 'neck', 'abs', 'obliques',
  'lowerBack', 'quads', 'hamstrings', 'glutes', 'adductors', 'abductors', 'calves', 'fullBody', 'cardio',
] as const
export type Muscle = (typeof MUSCLES)[number]

export const MUSCLE_NAMES: Record<Muscle, string> = {
  chest: 'Pectoraux', back: 'Dos', shoulders: 'Épaules', biceps: 'Biceps', triceps: 'Triceps',
  forearms: 'Avant-bras', traps: 'Trapèzes', neck: 'Cou', abs: 'Abdominaux', obliques: 'Obliques',
  lowerBack: 'Lombaires', quads: 'Quadriceps', hamstrings: 'Ischio-jambiers', glutes: 'Fessiers',
  adductors: 'Adducteurs', abductors: 'Abducteurs', calves: 'Mollets', fullBody: 'Corps entier', cardio: 'Cardio',
}

export const EQUIPMENTS = [
  'bodyweight', 'barbell', 'ezBar', 'dumbbell', 'kettlebell', 'cable', 'machine', 'smithMachine', 'band',
  'suspension', 'bench', 'pullUpBar', 'medicineBall', 'cardioMachine', 'other',
] as const
export type Equipment = (typeof EQUIPMENTS)[number]

export const EQUIPMENT_NAMES: Record<Equipment, string> = {
  bodyweight: 'Poids du corps', barbell: 'Barre', ezBar: 'Barre EZ', dumbbell: 'Haltères', kettlebell: 'Kettlebell',
  cable: 'Poulie', machine: 'Machine guidée', smithMachine: 'Smith machine', band: 'Élastique',
  suspension: 'TRX / sangles', bench: 'Banc', pullUpBar: 'Barre de traction', medicineBall: 'Medicine ball',
  cardioMachine: 'Appareil cardio', other: 'Autre',
}

export const MOVEMENTS = [
  'horizontalPush', 'verticalPush', 'horizontalPull', 'verticalPull', 'squat', 'hinge', 'lunge', 'elbowFlexion',
  'elbowExtension', 'shoulderRaise', 'isolation', 'core', 'locomotion', 'cardio', 'mobility',
] as const
export type Movement = (typeof MOVEMENTS)[number]

export const MOVEMENT_NAMES: Record<Movement, string> = {
  horizontalPush: 'Poussée horizontale', verticalPush: 'Poussée verticale', horizontalPull: 'Tirage horizontal',
  verticalPull: 'Tirage vertical', squat: 'Squat', hinge: 'Hip hinge', lunge: 'Fente', elbowFlexion: 'Flexion du coude',
  elbowExtension: 'Extension du coude', shoulderRaise: "Élévation d'épaule", isolation: 'Isolation', core: 'Gainage',
  locomotion: 'Locomotion', cardio: 'Cardio', mobility: 'Mobilité',
}

export const TRACKINGS = ['weightReps', 'bodyweightReps', 'reps', 'duration', 'weightDuration'] as const
export type Tracking = (typeof TRACKINGS)[number]

export const TRACKING_NAMES: Record<Tracking, string> = {
  weightReps: 'Charge et reps', bodyweightReps: 'Poids du corps (+ lest)', reps: 'Reps seules',
  duration: 'Durée', weightDuration: 'Charge et durée',
}

export const usesWeight = (t: Tracking) => t === 'weightReps' || t === 'bodyweightReps' || t === 'weightDuration'
export const usesReps = (t: Tracking) => t === 'weightReps' || t === 'bodyweightReps' || t === 'reps'
export const usesDuration = (t: Tracking) => t === 'duration' || t === 'weightDuration'
/** La charge est un lest ajouté au poids du corps (0 = sans lest). */
export const weightIsAddedLoad = (t: Tracking) => t === 'bodyweightReps'

/** Les 8 durées de repos autorisées (secondes). */
export const REST_DURATIONS = [30, 60, 90, 120, 150, 180, 210, 240] as const

export function restLabel(seconds: number): string {
  const m = Math.floor(seconds / 60)
  const s = seconds % 60
  if (m === 0) return `${s} s`
  if (s === 0) return `${m} min`
  return `${m} min ${s}`
}

export function closestRest(seconds: number): number {
  return REST_DURATIONS.reduce((best, d) => (Math.abs(d - seconds) < Math.abs(best - seconds) ? d : best), 120)
}

export const WEIGHT_INCREMENTS = [0.5, 1, 1.25, 2, 2.5, 4, 5] as const

/** Champs d'un exercice (intégré ou personnalisé). */
export interface ExerciseFields {
  name: string
  aliases: string[]
  primaryMuscle: Muscle
  secondaryMuscles: Muscle[]
  equipment: Equipment
  movement: Movement
  tracking: Tracking
  isUnilateral: boolean
  restSeconds: number
  weightIncrement: number
  instructions: string
}

/** Exercice tel que l'app l'utilise (bibliothèque + personnalisations). */
export interface Exercise extends ExerciseFields {
  id: string
  isBuiltIn: boolean
  isCustomized: boolean
  hidden: boolean
  archived: boolean
  notes: string
}

/** Série réalisée. */
export interface WorkoutSet {
  id: string
  reps: number
  weight: number
  durationSeconds: number
  /** Répétitions en réserve, null = non renseigné. */
  rir: number | null
  completedAt: number
}

/** Exercice dans une séance : nom, muscle, catégorie et suivi figés à l'ajout. */
export interface Entry {
  id: string
  exerciseId: string
  name: string
  primaryMuscle: Muscle
  movement: Movement
  tracking: Tracking
  sets: WorkoutSet[]
}

export interface RestTimer {
  /** Durée du repos lancé, ajustements ±15 s compris (secondes). */
  duration: number
  /** Durée au lancement, pour « Recommencer ». */
  baseDuration: number
  startedAt: number
  endsAt: number
  /** Temps restant figé pendant une pause (secondes), sinon null. */
  pausedRemaining: number | null
  exerciseName: string
}

export interface Session {
  id: string
  title: string
  titleCustom: boolean
  startedAt: number
  endedAt: number | null
  currentEntryId: string | null
  entries: Entry[]
  rest: RestTimer | null
}

/** Valeurs simples d'une série, pour les calculs. */
export interface SetValues {
  reps: number
  weight: number
  duration: number
  rir: number | null
  date: number
}

export const setValues = (s: WorkoutSet): SetValues => ({
  reps: s.reps, weight: s.weight, duration: s.durationSeconds, rir: s.rir, date: s.completedAt,
})
