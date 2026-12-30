import raw from '../data/catalog.json'
import type { Equipment, ExerciseFields, Movement, Muscle, Tracking } from './types'

/** Définition intégrée : identifiant stable + valeurs d'origine (défauts calculés comme dans GymCore). */
export interface Definition extends ExerciseFields {
  id: string
}

interface RawDefinition {
  id: string
  name: string
  primaryMuscle: string
  secondaryMuscles: string[]
  equipment: string
  movement: string
  tracking?: string
  isUnilateral?: boolean
  restSeconds?: number
  weightIncrement?: number
  aliases?: string[]
  instructions?: string
}

export function defaultWeightIncrement(e: Equipment): number {
  switch (e) {
    case 'barbell': case 'ezBar': case 'smithMachine': case 'cable': return 2.5
    case 'dumbbell': return 2
    case 'kettlebell': return 4
    case 'machine': return 5
    case 'medicineBall': case 'band': case 'cardioMachine': return 1
    default: return 2.5
  }
}

export function defaultRest(m: Movement, e: Equipment): number {
  switch (m) {
    case 'squat': case 'hinge': case 'horizontalPush': case 'verticalPush': case 'horizontalPull': case 'verticalPull':
      if (e === 'barbell' || e === 'smithMachine') return 150
      if (e === 'bodyweight' || e === 'band' || e === 'suspension' || e === 'bench') return 90
      return 120
    case 'lunge': case 'locomotion': return 90
    case 'elbowFlexion': case 'elbowExtension': case 'shoulderRaise': case 'isolation': return 90
    case 'core': case 'cardio': return 60
    case 'mobility': return 30
  }
}

export function defaultTracking(e: Equipment, m: Movement): Tracking {
  if (m === 'cardio' || m === 'mobility') return 'duration'
  switch (e) {
    case 'band': case 'suspension': return 'reps'
    case 'bodyweight': case 'pullUpBar': case 'bench': return 'bodyweightReps'
    case 'cardioMachine': return 'duration'
    default: return 'weightReps'
  }
}

function build(r: RawDefinition): Definition {
  const equipment = r.equipment as Equipment
  const movement = r.movement as Movement
  const primaryMuscle = r.primaryMuscle as Muscle
  return {
    id: r.id,
    name: r.name,
    aliases: r.aliases ?? [],
    primaryMuscle,
    secondaryMuscles: (r.secondaryMuscles as Muscle[]).filter((m) => m !== primaryMuscle),
    equipment,
    movement,
    tracking: (r.tracking as Tracking) ?? defaultTracking(equipment, movement),
    isUnilateral: r.isUnilateral ?? false,
    restSeconds: r.restSeconds ?? defaultRest(movement, equipment),
    weightIncrement: r.weightIncrement ?? defaultWeightIncrement(equipment),
    instructions: r.instructions ?? '',
  }
}

export const CATALOG_VERSION: number = raw.version
export const CATALOG: Definition[] = (raw.exercises as RawDefinition[]).map(build)
const BY_ID = new Map(CATALOG.map((d) => [d.id, d]))
export const definition = (id: string) => BY_ID.get(id)
