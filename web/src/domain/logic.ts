import type { Movement, RestTimer, SetValues, Tracking } from './types'
import { usesReps } from './types'

// ─── Contrôles −/+ ───────────────────────────────────────────────────────────

export const stepReps = (reps: number, delta: number) => Math.min(Math.max(reps + delta, 0), 999)

/** Incrément de charge aligné sur le pas, sans dérive des flottants (81 kg, pas 2,5 : + → 82,5 ; − → 80). */
export function stepWeight(weight: number, step: number, direction: number): number {
  if (step <= 0 || direction === 0) return weight
  const ratio = weight / step
  const aligned = Math.abs(ratio - Math.round(ratio)) < 1e-4
  const next = aligned ? (Math.round(ratio) + direction) * step : (direction > 0 ? Math.ceil(ratio) : Math.floor(ratio)) * step
  return Math.min(Math.max(Math.round(next * 100) / 100, 0), 1000)
}

/** Pas de la durée : la minute pour le cardio, 5 s sinon. */
export const durationStep = (m: Movement) => (m === 'cardio' ? 60 : 5)

export function stepDuration(seconds: number, step: number, direction: number): number {
  if (step <= 0 || direction === 0) return seconds
  const next = seconds % step === 0 ? seconds + direction * step : direction > 0 ? (Math.floor(seconds / step) + 1) * step : Math.floor(seconds / step) * step
  return Math.min(Math.max(next, 0), 6 * 3600)
}

/** Cadence d'un bouton maintenu : accélère, puis multiplie le pas. */
export const REPEAT_INITIAL_DELAY = 400
export function repeatStage(tick: number): { interval: number; multiplier: number } {
  if (tick >= 60) return { interval: 60, multiplier: 5 }
  if (tick >= 35) return { interval: 70, multiplier: 2 }
  if (tick >= 20) return { interval: 70, multiplier: 1 }
  if (tick >= 6) return { interval: 100, multiplier: 1 }
  return { interval: 180, multiplier: 1 }
}

// ─── Préremplissage ──────────────────────────────────────────────────────────

export interface Suggestion {
  reps: number
  weight: number
  duration: number
  rir: number | null
}

export function fallbackSuggestion(t: Tracking, m: Movement): Suggestion {
  switch (t) {
    case 'weightReps': return { reps: 10, weight: 20, duration: 0, rir: null }
    case 'bodyweightReps': case 'reps': return { reps: 10, weight: 0, duration: 0, rir: null }
    case 'duration': return { reps: 0, weight: 0, duration: m === 'cardio' ? 600 : 30, rir: null }
    case 'weightDuration': return { reps: 0, weight: 20, duration: 30, rir: null }
  }
}

/** Dernière série de la séance, sinon série de même rang lors de la dernière séance, sinon défaut. */
export function prefill(current: SetValues[], lastSession: SetValues[], fallback: Suggestion): Suggestion {
  const ref = current.length > 0 ? current[current.length - 1] : lastSession.length > 0 ? lastSession[Math.min(current.length, lastSession.length - 1)] : null
  if (!ref) return fallback
  return {
    reps: ref.reps > 0 ? ref.reps : fallback.reps,
    weight: ref.weight,
    duration: ref.duration > 0 ? ref.duration : fallback.duration,
    rir: ref.rir,
  }
}

// ─── Records ─────────────────────────────────────────────────────────────────

export type RecordKind = 'maxWeight' | 'estimatedOneRepMax' | 'maxSetVolume' | 'maxReps' | 'longestDuration'

export const RECORD_TITLES: Record<RecordKind, string> = {
  maxWeight: 'Charge max', estimatedOneRepMax: '1RM estimé', maxSetVolume: 'Volume / série',
  maxReps: 'Reps max', longestDuration: 'Durée max',
}

export function applicableRecords(t: Tracking): RecordKind[] {
  switch (t) {
    case 'weightReps': return ['maxWeight', 'estimatedOneRepMax', 'maxSetVolume']
    case 'bodyweightReps': return ['maxReps', 'maxWeight']
    case 'reps': return ['maxReps']
    case 'duration': return ['longestDuration']
    case 'weightDuration': return ['maxWeight', 'longestDuration']
  }
}

/** Formule d'Epley. */
export function oneRepMax(weight: number, reps: number): number {
  if (reps <= 0 || weight <= 0) return 0
  return reps === 1 ? weight : weight * (1 + reps / 30)
}

export function recordValue(kind: RecordKind, s: SetValues): number {
  switch (kind) {
    case 'maxWeight': return s.reps > 0 || s.duration > 0 ? s.weight : 0
    case 'estimatedOneRepMax': return oneRepMax(s.weight, s.reps)
    case 'maxSetVolume': return s.reps * s.weight
    case 'maxReps': return s.reps
    case 'longestDuration': return s.duration
  }
}

export function bests(sets: SetValues[], kinds: RecordKind[]): Partial<Record<RecordKind, { value: number; set: SetValues }>> {
  const result: Partial<Record<RecordKind, { value: number; set: SetValues }>> = {}
  for (const s of [...sets].sort((a, b) => a.date - b.date)) {
    for (const k of kinds) {
      const v = recordValue(k, s)
      if (v <= 0) continue
      const cur = result[k]
      if (cur && v <= cur.value + 1e-4) continue
      result[k] = { value: v, set: s }
    }
  }
  return result
}

/** Records battus par `candidate` ; aucun sans historique préalable. */
export function improvedRecords(previous: SetValues[], candidate: SetValues, kinds: RecordKind[]): RecordKind[] {
  if (previous.length === 0) return []
  const before = bests(previous, kinds)
  if (Object.keys(before).length === 0) return []
  return kinds.filter((k) => {
    const v = recordValue(k, candidate)
    if (v <= 0) return false
    const old = before[k]
    return !old || v > old.value + 1e-4
  })
}

// ─── Titre de séance ─────────────────────────────────────────────────────────

export const DEFAULT_TITLE = 'Séance libre'

/** Les deux muscles principaux les plus travaillés (un élément par série). */
export function sessionTitle(muscles: string[]): string {
  const counts = new Map<string, number>()
  const first = new Map<string, number>()
  muscles.forEach((m, i) => {
    if (!m) return
    counts.set(m, (counts.get(m) ?? 0) + 1)
    if (!first.has(m)) first.set(m, i)
  })
  const ranked = [...counts.keys()].sort((a, b) => (counts.get(b)! - counts.get(a)!) || (first.get(a)! - first.get(b)!))
  return ranked.length ? ranked.slice(0, 2).join(' & ') : DEFAULT_TITLE
}

// ─── Recherche ───────────────────────────────────────────────────────────────

export function normalize(text: string): string {
  return text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim()
}

export function matchesSearch(query: string, name: string, aliases: string[] = []): boolean {
  const tokens = normalize(query).split(' ').filter(Boolean)
  if (tokens.length === 0) return true
  const haystack = normalize([name, ...aliases].join(' '))
  return tokens.every((t) => haystack.includes(t))
}

export function searchRank(query: string, name: string): number {
  const q = normalize(query)
  const n = normalize(name)
  return n.startsWith(q) ? 0 : n.includes(q) ? 1 : 2
}

// ─── Chrono de repos ─────────────────────────────────────────────────────────

export const remaining = (r: RestTimer, now: number) => Math.max(0, r.pausedRemaining ?? (r.endsAt - now) / 1000)
export const isFinished = (r: RestTimer, now: number) => remaining(r, now) <= 0
export const overtime = (r: RestTimer, now: number) => (r.pausedRemaining !== null ? 0 : Math.max(0, (now - r.endsAt) / 1000))
export const progress = (r: RestTimer, now: number) => (r.duration <= 0 ? 1 : Math.min(1, Math.max(0, 1 - remaining(r, now) / r.duration)))

export function startRest(duration: number, exerciseName: string, now: number): RestTimer {
  return { duration, baseDuration: duration, startedAt: now, endsAt: now + duration * 1000, pausedRemaining: null, exerciseName }
}

/** ±15 s : ne modifie que le repos en cours. */
export function addRest(r: RestTimer, seconds: number, now: number): RestTimer {
  const rem = remaining(r, now)
  const next = Math.max(0, rem + seconds)
  const duration = Math.max(0, r.duration + (next - rem))
  return r.pausedRemaining !== null ? { ...r, duration, pausedRemaining: next } : { ...r, duration, endsAt: now + next * 1000 }
}

export function togglePause(r: RestTimer, now: number): RestTimer {
  if (r.pausedRemaining !== null) return { ...r, endsAt: now + r.pausedRemaining * 1000, pausedRemaining: null }
  return { ...r, pausedRemaining: remaining(r, now) }
}

export const MAX_OVERTIME = 30 * 60

/** Garder l'écran allumé : séance active, réglage activé, app visible. */
export const shouldKeepAwake = (sessionActive: boolean, enabled: boolean, visible: boolean) => sessionActive && enabled && visible

// ─── Historique ──────────────────────────────────────────────────────────────

export function groupByMonth<T>(items: T[], date: (t: T) => number): { month: number; items: T[] }[] {
  const groups = new Map<number, T[]>()
  for (const item of items) {
    const d = new Date(date(item))
    const key = new Date(d.getFullYear(), d.getMonth(), 1).getTime()
    groups.set(key, [...(groups.get(key) ?? []), item])
  }
  return [...groups.entries()]
    .sort((a, b) => b[0] - a[0])
    .map(([month, list]) => ({ month, items: list.sort((a, b) => date(b) - date(a)) }))
}

export const setVolume = (s: SetValues) => s.reps * s.weight
export const isRepsTracking = usesReps
