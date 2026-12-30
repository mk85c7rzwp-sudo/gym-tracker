import type { SetValues, Tracking } from './types'
import { usesDuration, usesReps, usesWeight, weightIsAddedLoad } from './types'
import { rirLabel } from './rir'

/** « 80 », « 82,5 », « 81,25 ». */
export function weightString(w: number): string {
  const rounded = Math.round(w * 100) / 100
  return rounded.toLocaleString('fr-FR', { maximumFractionDigits: 2, useGrouping: false })
}

export const withUnit = (w: number) => `${weightString(w)} kg`

/** Volume lisible : « 850 kg », « 8,4 t ». */
export function volumeString(kg: number): string {
  if (kg >= 1000) {
    const tons = Math.round(kg / 100) / 10
    return `${tons.toLocaleString('fr-FR', { maximumFractionDigits: 1 })} t`
  }
  return withUnit(Math.round(kg))
}

/** Chrono : « 1:30 ». Arrondi à la seconde supérieure. */
export function clock(seconds: number): string {
  const total = Math.max(0, Math.ceil(seconds - 1e-9))
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}`
}

/** Dépassement : « +0:42 ». */
export function overtimeString(seconds: number): string {
  const total = Math.max(0, Math.floor(seconds))
  return `+${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}`
}

/** Durée écoulée : « 05:12 », « 1:04:09 ». */
export function elapsed(seconds: number): string {
  const total = Math.max(0, Math.floor(seconds))
  const h = Math.floor(total / 3600)
  const m = Math.floor((total % 3600) / 60)
  const s = total % 60
  const pad = (n: number) => String(n).padStart(2, '0')
  return h > 0 ? `${h}:${pad(m)}:${pad(s)}` : `${pad(m)}:${pad(s)}`
}

/** « 42 min », « 1 h 04 », « 2 h ». */
export function shortDuration(seconds: number): string {
  const totalMinutes = Math.max(0, Math.round(seconds / 60))
  const h = Math.floor(totalMinutes / 60)
  const m = totalMinutes % 60
  if (h === 0) return `${m} min`
  if (m === 0) return `${h} h`
  return `${h} h ${String(m).padStart(2, '0')}`
}

export function weightLabel(w: number, t: Tracking): string {
  if (!weightIsAddedLoad(t)) return withUnit(w)
  return w > 0 ? `+${withUnit(w)}` : 'PDC'
}

/** Composants d'une série : ["8 reps", "80 kg", "RIR 2"]. */
export function components(v: SetValues, t: Tracking): string[] {
  const parts: string[] = []
  if (usesReps(t)) parts.push(`${v.reps} reps`)
  if (usesWeight(t)) parts.push(weightLabel(v.weight, t))
  if (usesDuration(t)) parts.push(clock(v.duration))
  if (usesReps(t) && v.rir !== null) parts.push(`RIR ${rirLabel(v.rir)}`)
  return parts
}

/** Bouton de validation : « 80 kg × 8 · RIR 2 ». */
export function validationSummary(v: SetValues, t: Tracking): string {
  const d = clock(v.duration)
  let text: string
  switch (t) {
    case 'weightReps': case 'bodyweightReps': text = `${weightLabel(v.weight, t)} × ${v.reps}`; break
    case 'reps': text = `${v.reps} reps`; break
    case 'duration': text = d; break
    case 'weightDuration': text = `${weightLabel(v.weight, t)} × ${d}`; break
  }
  if (usesReps(t) && v.rir !== null) text += ` · RIR ${rirLabel(v.rir)}`
  return text
}

/** Forme courte « précédent » : « 80 × 8 @2 ». */
export function compact(v: SetValues, t: Tracking): string {
  const w = weightString(v.weight)
  const d = clock(v.duration)
  let text: string
  switch (t) {
    case 'weightReps': text = `${w} × ${v.reps}`; break
    case 'bodyweightReps': text = v.weight > 0 ? `+${w} × ${v.reps}` : `PDC × ${v.reps}`; break
    case 'reps': text = `${v.reps} reps`; break
    case 'duration': text = d; break
    case 'weightDuration': text = `${w} × ${d}`; break
  }
  if (usesReps(t) && v.rir !== null) text += ` @${rirLabel(v.rir)}`
  return text
}

const dateFmt = (opts: Intl.DateTimeFormatOptions) => new Intl.DateTimeFormat('fr-FR', opts)
export const dayMonth = (t: number) => dateFmt({ day: 'numeric', month: 'short' }).format(t)
export const fullDate = (t: number) => dateFmt({ weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }).format(t)
export const monthYear = (t: number) => {
  const s = dateFmt({ month: 'long', year: 'numeric' }).format(t)
  return s.charAt(0).toUpperCase() + s.slice(1)
}
