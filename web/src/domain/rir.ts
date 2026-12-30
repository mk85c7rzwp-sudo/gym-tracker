import type { Movement, Tracking } from './types'
import { usesReps } from './types'

export const RIR_VALUES = [0, 1, 2, 3, 4, 5] as const
export const RIR_MAX = 5

export const rirLabel = (v: number) => (v >= RIR_MAX ? `${RIR_MAX}+` : `${Math.max(0, v)}`)

export const clampRIR = (v: number | null): number | null => (v === null ? null : Math.min(Math.max(v, 0), RIR_MAX))

/** RIR seulement pour des séries en répétitions, hors cardio et mobilité. */
export const rirApplicable = (t: Tracking, m: Movement) => usesReps(t) && m !== 'cardio' && m !== 'mobility'

/** Toucher la pastille déjà sélectionnée revient à « non renseigné ». */
export const toggleRIR = (current: number | null, tapped: number) => (current === tapped ? null : clampRIR(tapped))
