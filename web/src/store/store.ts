import { definition } from '../domain/catalog'
import { validationSummary } from '../domain/format'
import * as L from '../domain/logic'
import { rirApplicable, toggleRIR } from '../domain/rir'
import type { Entry, Exercise, ExerciseFields, Session, SetValues, Tracking, WorkoutSet } from '../domain/types'
import { MUSCLE_NAMES, setValues, usesDuration, usesReps, usesWeight } from '../domain/types'
import type { Persistence } from './persistence'
import type { AppState, CustomExercise, Settings } from './state'
import { activeSession, allExercises, diffFields, emptyState, findExercise, finishedSessions, isAppState } from './state'

/** Série en préparation. */
export interface Draft {
  reps: number
  weight: number
  duration: number
  rir: number | null
}

export interface LastPerformance {
  date: number
  sets: SetValues[]
  tracking: Tracking
}

export interface Undoable {
  token: number
  entryId: string
  setId: string
  setNumber: number
}

export interface Celebration {
  token: number
  exerciseName: string
  kinds: L.RecordKind[]
}

/** État de l'écran de séance (non enregistré). */
export interface WorkoutUI {
  draft: Draft
  lastPerformance: LastPerformance | null
  undoable: Undoable | null
  restPrompt: boolean
  celebration: Celebration | null
  pickerOpen: boolean
}

export type RemovalOutcome = 'deleted' | 'archived' | 'hidden'

export const DOUBLE_TAP_MS = 600
export const UNDO_MS = 4000

let idCounter = 0
const newId = (prefix: string) => `${prefix}-${Date.now().toString(36)}-${(idCounter++).toString(36)}-${Math.random().toString(36).slice(2, 7)}`

/**
 * Source de vérité de l'app web. Chaque action modifie l'état puis l'enregistre immédiatement.
 * Parcours de séance : docs/UX_SEANCE.md.
 */
export class AppStore {
  state: AppState = emptyState()
  ui: WorkoutUI = { draft: { reps: 10, weight: 20, duration: 30, rir: null }, lastPerformance: null, undoable: null, restPrompt: false, celebration: null, pickerOpen: false }
  loaded = false

  private listeners = new Set<() => void>()
  private lastValidationAt = -Infinity
  private lastValidatedEntryId: string | null = null
  private token = 0
  private undoTimer: ReturnType<typeof setTimeout> | null = null
  private celebrationTimer: ReturnType<typeof setTimeout> | null = null

  constructor(private persistence: Persistence, private now: () => number = Date.now) {}

  async load() {
    const saved = await this.persistence.load()
    if (saved && isAppState(saved)) this.state = { ...emptyState(), ...saved, settings: { ...emptyState().settings, ...saved.settings } }
    this.loaded = true
    const active = this.active
    if (active?.rest && L.overtime(active.rest, this.now()) > L.MAX_OVERTIME) this.mutateSession(active.id, (s) => ({ ...s, rest: null }))
    this.refreshDraft()
    this.emit()
  }

  // ─── Abonnement ────────────────────────────────────────────────────────────

  subscribe = (fn: () => void) => {
    this.listeners.add(fn)
    return () => { this.listeners.delete(fn) }
  }

  private emit() {
    for (const fn of this.listeners) fn()
  }

  private commit(next: AppState) {
    this.state = next
    this.persistence.save(next)
    this.emit()
  }

  private setUI(patch: Partial<WorkoutUI>) {
    this.ui = { ...this.ui, ...patch }
    this.emit()
  }

  private mutateSession(id: string, fn: (s: Session) => Session) {
    this.commit({ ...this.state, sessions: this.state.sessions.map((s) => (s.id === id ? fn(s) : s)) })
  }

  // ─── Lecture ───────────────────────────────────────────────────────────────

  get active(): Session | null { return activeSession(this.state) }
  get history(): Session[] { return finishedSessions(this.state) }
  get exercises(): Exercise[] { return allExercises(this.state) }
  exercise(id: string) { return findExercise(this.state, id) }

  get currentEntry(): Entry | null {
    const s = this.active
    if (!s || s.entries.length === 0) return null
    return s.entries.find((e) => e.id === s.currentEntryId) ?? s.entries[s.entries.length - 1]
  }

  get nextEntry(): Entry | null {
    const s = this.active
    const cur = this.currentEntry
    if (!s || !cur) return null
    const i = s.entries.findIndex((e) => e.id === cur.id)
    return s.entries[i + 1] ?? null
  }

  get nextSetNumber() { return (this.currentEntry?.sets.length ?? 0) + 1 }

  get rirShown(): boolean {
    const e = this.currentEntry
    return !!e && this.state.settings.rirEnabled && rirApplicable(e.tracking, e.movement)
  }

  get canValidate(): boolean {
    const e = this.currentEntry
    if (!e) return false
    const d = this.ui.draft
    if (usesReps(e.tracking) && d.reps === 0) return false
    if (usesDuration(e.tracking) && d.duration === 0) return false
    return true
  }

  get draftSummary(): string {
    const e = this.currentEntry
    if (!e) return ''
    const d = this.ui.draft
    return validationSummary({ ...d, rir: this.rirShown ? d.rir : null, date: 0 }, e.tracking)
  }

  previousSet(rank: number): SetValues | null {
    return this.ui.lastPerformance?.sets[rank - 1] ?? null
  }

  /** Dernière séance terminée où l'exercice a été réalisé (hors séance en cours). */
  lastPerformance(exerciseId: string, excludeSessionId?: string): LastPerformance | null {
    for (const s of this.history) {
      if (s.id === excludeSessionId) continue
      const entry = s.entries.find((e) => e.exerciseId === exerciseId && e.sets.length > 0)
      if (entry) return { date: s.startedAt, sets: entry.sets.map(setValues), tracking: entry.tracking }
    }
    return null
  }

  /** Séries par séance terminée pour un exercice (statistiques), de la plus ancienne à la plus récente. */
  exerciseHistory(exerciseId: string): { date: number; sets: SetValues[] }[] {
    return this.history
      .map((s) => ({ date: s.startedAt, sets: s.entries.filter((e) => e.exerciseId === exerciseId).flatMap((e) => e.sets.map(setValues)) }))
      .filter((h) => h.sets.length > 0)
      .reverse()
  }

  allSetsOf(exerciseId: string): SetValues[] {
    return this.state.sessions.flatMap((s) => s.entries.filter((e) => e.exerciseId === exerciseId).flatMap((e) => e.sets.map(setValues)))
  }

  lastPerformedAt(exerciseId: string): number | null {
    return this.lastPerformance(exerciseId)?.date ?? null
  }

  get restDuration(): number {
    const e = this.currentEntry
    return (e && this.exercise(e.exerciseId)?.restSeconds) || 120
  }

  /** Repos lancé par « Démarrer le repos » : celui de l'exercice de la dernière validation. */
  get pendingRestDuration(): number {
    const s = this.active
    const entry = s?.entries.find((e) => e.id === this.lastValidatedEntryId) ?? this.currentEntry
    return (entry && this.exercise(entry.exerciseId)?.restSeconds) || 120
  }

  // ─── Séance ────────────────────────────────────────────────────────────────

  startSession() {
    if (this.active) return
    const session: Session = { id: newId('s'), title: L.DEFAULT_TITLE, titleCustom: false, startedAt: this.now(), endedAt: null, currentEntryId: null, entries: [], rest: null }
    this.resetTransient()
    this.commit({ ...this.state, sessions: [...this.state.sessions, session] })
    this.setUI({ pickerOpen: true })
  }

  /** Nouvelle séance avec les mêmes exercices et le même ordre, sans aucune série. */
  repeatSession(sourceId: string): boolean {
    if (this.active) return false
    const source = this.state.sessions.find((s) => s.id === sourceId)
    if (!source) return false
    const entries = source.entries
      .map((e) => this.exercise(e.exerciseId))
      .filter((x): x is Exercise => !!x)
      .map((x) => this.makeEntry(x))
    const session: Session = { id: newId('s'), title: L.DEFAULT_TITLE, titleCustom: false, startedAt: this.now(), endedAt: null, currentEntryId: entries[0]?.id ?? null, entries, rest: null }
    this.resetTransient()
    this.commit({ ...this.state, sessions: [...this.state.sessions, session] })
    this.refreshDraft()
    this.setUI({ pickerOpen: entries.length === 0 })
    return true
  }

  /** Termine la séance. Retourne false si elle était vide (supprimée). */
  finishSession(): boolean {
    const s = this.active
    if (!s) return false
    const entries = s.entries.filter((e) => e.sets.length > 0)
    this.resetTransient()
    if (entries.length === 0) {
      this.commit({ ...this.state, sessions: this.state.sessions.filter((x) => x.id !== s.id) })
      return false
    }
    const strength = entries.filter((e) => e.movement !== 'cardio' && e.movement !== 'mobility')
    const muscles = (list: Entry[]) => list.flatMap((e) => e.sets.map(() => MUSCLE_NAMES[e.primaryMuscle]))
    const title = s.titleCustom ? s.title : L.sessionTitle(strength.length ? muscles(strength) : muscles(entries))
    this.mutateSession(s.id, (x) => ({ ...x, entries, endedAt: this.now(), currentEntryId: null, rest: null, title }))
    this.setUI({ lastPerformance: null })
    return true
  }

  discardSession() {
    const s = this.active
    if (!s) return
    this.resetTransient()
    this.commit({ ...this.state, sessions: this.state.sessions.filter((x) => x.id !== s.id) })
  }

  private makeEntry(x: Exercise): Entry {
    return { id: newId('e'), exerciseId: x.id, name: x.name, primaryMuscle: x.primaryMuscle, movement: x.movement, tracking: x.tracking, sets: [] }
  }

  addExercise(exerciseId: string) {
    const s = this.active
    const x = this.exercise(exerciseId)
    if (!s || !x) return
    const entry = this.makeEntry(x)
    this.mutateSession(s.id, (v) => ({ ...v, entries: [...v.entries, entry], currentEntryId: entry.id }))
    this.ui = { ...this.ui, pickerOpen: false }
    this.refreshDraft()
  }

  selectEntry(entryId: string) {
    const s = this.active
    if (!s || s.currentEntryId === entryId) return
    this.mutateSession(s.id, (v) => ({ ...v, currentEntryId: entryId }))
    this.refreshDraft()
  }

  goToNextExercise() {
    const next = this.nextEntry
    if (next) this.selectEntry(next.id)
    else this.setUI({ pickerOpen: true })
  }

  removeEntry(entryId: string) {
    const s = this.active
    if (!s) return
    const remaining = s.entries.filter((e) => e.id !== entryId)
    this.mutateSession(s.id, (v) => ({ ...v, entries: remaining, currentEntryId: v.currentEntryId === entryId ? remaining[remaining.length - 1]?.id ?? null : v.currentEntryId }))
    if (this.ui.undoable?.entryId === entryId) this.clearUndo()
    this.refreshDraft()
  }

  setPickerOpen(open: boolean) { this.setUI({ pickerOpen: open }) }

  // ─── Série en préparation ──────────────────────────────────────────────────

  private setDraft(patch: Partial<Draft>) { this.setUI({ draft: { ...this.ui.draft, ...patch } }) }

  stepReps(delta: number) { this.setDraft({ reps: L.stepReps(this.ui.draft.reps, delta) }) }

  stepWeight(direction: number, multiplier = 1) {
    const e = this.currentEntry
    const step = (e && this.exercise(e.exerciseId)?.weightIncrement) || 2.5
    this.setDraft({ weight: L.stepWeight(this.ui.draft.weight, step * multiplier, direction) })
  }

  stepDuration(direction: number, multiplier = 1) {
    const e = this.currentEntry
    this.setDraft({ duration: L.stepDuration(this.ui.draft.duration, L.durationStep(e?.movement ?? 'isolation') * multiplier, direction) })
  }

  tapRIR(value: number) { this.setDraft({ rir: toggleRIR(this.ui.draft.rir, value) }) }

  // ─── Séries ────────────────────────────────────────────────────────────────

  /** Enregistre la série en préparation. Ne démarre pas le repos. Double validation < 0,6 s ignorée. */
  validateSet(): boolean {
    const s = this.active
    const entry = this.currentEntry
    if (!s || !entry || !this.canValidate) return false
    const now = this.now()
    if (now - this.lastValidationAt < DOUBLE_TAP_MS) return false
    this.lastValidationAt = now

    const t = entry.tracking
    const d = this.ui.draft
    const set: WorkoutSet = {
      id: newId('w'),
      reps: usesReps(t) ? d.reps : 0,
      weight: usesWeight(t) ? d.weight : 0,
      durationSeconds: usesDuration(t) ? d.duration : 0,
      rir: this.rirShown ? d.rir : null,
      completedAt: now,
    }
    const previous = this.allSetsOf(entry.exerciseId)
    const improved = L.improvedRecords(previous, setValues(set), L.applicableRecords(t))

    this.mutateSession(s.id, (v) => ({
      ...v,
      rest: null, // la validation marque la fin du repos précédent
      entries: v.entries.map((e) => (e.id === entry.id ? { ...e, sets: [...e.sets, set] } : e)),
    }))
    this.lastValidatedEntryId = entry.id
    this.offerUndo({ token: ++this.token, entryId: entry.id, setId: set.id, setNumber: entry.sets.length + 1 })
    if (improved.length) this.celebrate({ token: ++this.token, exerciseName: entry.name, kinds: improved })
    this.ui = { ...this.ui, restPrompt: true }
    this.refreshDraft()
    return true
  }

  /** Annule la dernière validation et remet ses valeurs dans les contrôles. */
  undoLastValidation() {
    const u = this.ui.undoable
    const s = this.active
    if (!u || !s) return
    const entry = s.entries.find((e) => e.id === u.entryId)
    const set = entry?.sets.find((x) => x.id === u.setId)
    this.clearUndo()
    if (!entry || !set) return
    this.mutateSession(s.id, (v) => ({
      ...v,
      currentEntryId: entry.id,
      entries: v.entries.map((e) => (e.id === entry.id ? { ...e, sets: e.sets.filter((x) => x.id !== set.id) } : e)),
    }))
    this.lastValidationAt = -Infinity
    this.refreshDraft()
    this.setUI({ draft: { reps: set.reps || this.ui.draft.reps, weight: set.weight, duration: set.durationSeconds || this.ui.draft.duration, rir: set.rir }, restPrompt: this.active?.rest ? this.ui.restPrompt : false })
  }

  updateSet(entryId: string, setId: string, values: Partial<Pick<WorkoutSet, 'reps' | 'weight' | 'durationSeconds' | 'rir'>>) {
    const s = this.state.sessions.find((x) => x.entries.some((e) => e.id === entryId))
    if (!s) return
    this.mutateSession(s.id, (v) => ({
      ...v,
      entries: v.entries.map((e) => (e.id === entryId ? { ...e, sets: e.sets.map((x) => (x.id === setId ? { ...x, ...values } : x)) } : e)),
    }))
    this.refreshDraft()
  }

  deleteSet(entryId: string, setId: string) {
    const s = this.state.sessions.find((x) => x.entries.some((e) => e.id === entryId))
    if (!s) return
    if (this.ui.undoable?.setId === setId) this.clearUndo()
    this.mutateSession(s.id, (v) => ({
      ...v,
      entries: v.entries.map((e) => (e.id === entryId ? { ...e, sets: e.sets.filter((x) => x.id !== setId) } : e)),
    }))
    this.refreshDraft()
  }

  // ─── Repos ─────────────────────────────────────────────────────────────────

  /** Action « Démarrer le repos » : seul moyen de lancer le chrono. */
  startRest() {
    const s = this.active
    if (!s) return
    const entry = s.entries.find((e) => e.id === this.lastValidatedEntryId) ?? this.currentEntry
    const rest = L.startRest(this.pendingRestDuration, entry?.name ?? '', this.now())
    this.mutateSession(s.id, (v) => ({ ...v, rest }))
    this.setUI({ restPrompt: false })
  }

  /** Recommence depuis la durée initiale (sans les ±15 s). */
  restartRest() {
    const s = this.active
    if (!s?.rest) return this.startRest()
    const rest = L.startRest(s.rest.baseDuration, s.rest.exerciseName, this.now())
    this.mutateSession(s.id, (v) => ({ ...v, rest }))
    this.setUI({ restPrompt: false })
  }

  addRest(seconds: number) {
    const s = this.active
    if (!s?.rest) return
    const rest = L.addRest(s.rest, seconds, this.now())
    this.mutateSession(s.id, (v) => ({ ...v, rest }))
  }

  togglePauseRest() {
    const s = this.active
    if (!s?.rest || (L.isFinished(s.rest, this.now()) && s.rest.pausedRemaining === null)) return
    const rest = L.togglePause(s.rest, this.now())
    this.mutateSession(s.id, (v) => ({ ...v, rest }))
  }

  /** Arrête le repos, ou ferme le bandeau de dépassement. */
  stopRest() {
    const s = this.active
    if (!s) return
    this.mutateSession(s.id, (v) => ({ ...v, rest: null }))
    this.setUI({ restPrompt: false })
  }

  dismissRestPrompt() { this.setUI({ restPrompt: false }) }

  /** Durée choisie parmi les 8 : enregistrée sur l'exercice affiché (séries et séances suivantes). */
  setRestDuration(seconds: number) {
    const e = this.currentEntry
    if (e) this.updateExercise(e.exerciseId, { restSeconds: seconds })
  }

  // ─── Bibliothèque ──────────────────────────────────────────────────────────

  createExercise(fields: ExerciseFields, notes = ''): string {
    const ex: CustomExercise = { ...fields, id: newId('c'), notes, hidden: false, archived: false, createdAt: this.now() }
    this.commit({ ...this.state, customExercises: [...this.state.customExercises, ex] })
    return ex.id
  }

  updateExercise(id: string, fields: Partial<ExerciseFields>, notes?: string) {
    const base = definition(id)
    if (base) {
      const o = this.state.overrides[id] ?? {}
      const merged = diffFields(base, { ...base, ...o.fields, ...fields })
      this.commit({ ...this.state, overrides: { ...this.state.overrides, [id]: { ...o, fields: merged, ...(notes !== undefined ? { notes } : {}) } } })
    } else {
      this.commit({
        ...this.state,
        customExercises: this.state.customExercises.map((c) => (c.id === id ? { ...c, ...fields, ...(notes !== undefined ? { notes } : {}) } : c)),
      })
    }
  }

  restoreDefaults(id: string) {
    if (!definition(id)) return
    const o = this.state.overrides[id] ?? {}
    this.commit({ ...this.state, overrides: { ...this.state.overrides, [id]: { ...o, fields: {} } } })
  }

  setHidden(id: string, hidden: boolean) {
    if (definition(id)) {
      const o = this.state.overrides[id] ?? {}
      this.commit({ ...this.state, overrides: { ...this.state.overrides, [id]: { ...o, hidden } } })
    } else {
      this.commit({ ...this.state, customExercises: this.state.customExercises.map((c) => (c.id === id ? { ...c, hidden } : c)) })
    }
  }

  unarchive(id: string) {
    this.commit({ ...this.state, customExercises: this.state.customExercises.map((c) => (c.id === id ? { ...c, archived: false } : c)) })
  }

  isUsed(id: string) { return this.state.sessions.some((s) => s.entries.some((e) => e.exerciseId === id)) }

  removalOutcome(id: string): RemovalOutcome {
    if (definition(id)) return 'hidden'
    return this.isUsed(id) ? 'archived' : 'deleted'
  }

  /** Intégré : masqué. Personnalisé : supprimé s'il n'a jamais servi, archivé sinon. L'historique n'est jamais touché. */
  removeExercise(id: string): RemovalOutcome {
    const outcome = this.removalOutcome(id)
    if (outcome === 'hidden') this.setHidden(id, true)
    else if (outcome === 'archived') this.commit({ ...this.state, customExercises: this.state.customExercises.map((c) => (c.id === id ? { ...c, archived: true } : c)) })
    else this.commit({ ...this.state, customExercises: this.state.customExercises.filter((c) => c.id !== id) })
    return outcome
  }

  duplicateExercise(id: string): string | null {
    const x = this.exercise(id)
    if (!x) return null
    const names = new Set(this.exercises.map((e) => e.name))
    let name = `${x.name} (copie)`
    for (let i = 2; names.has(name); i++) name = `${x.name} (copie) ${i}`
    const { id: _id, isBuiltIn: _b, isCustomized: _c, hidden: _h, archived: _a, notes, ...fields } = x
    return this.createExercise({ ...fields, name }, notes)
  }

  // ─── Historique et réglages ────────────────────────────────────────────────

  deleteSession(id: string) {
    this.commit({ ...this.state, sessions: this.state.sessions.filter((s) => s.id !== id) })
  }

  renameSession(id: string, title: string) {
    const t = title.trim()
    if (!t) return
    this.mutateSession(id, (s) => ({ ...s, title: t, titleCustom: true }))
  }

  updateSettings(patch: Partial<Settings>) {
    this.commit({ ...this.state, settings: { ...this.state.settings, ...patch } })
  }

  exportBackup(): string {
    return JSON.stringify({ app: 'GymTracker', exportedAt: new Date(this.now()).toISOString(), state: this.state }, null, 1)
  }

  importBackup(json: string): boolean {
    try {
      const parsed = JSON.parse(json)
      const state = parsed?.state ?? parsed
      if (!isAppState(state)) return false
      this.resetTransient()
      this.commit({ ...emptyState(), ...state })
      this.refreshDraft()
      return true
    } catch {
      return false
    }
  }

  // ─── Privé ─────────────────────────────────────────────────────────────────

  /** Dernière performance et valeurs de la série en préparation. */
  private refreshDraft() {
    const entry = this.currentEntry
    if (!entry) {
      this.setUI({ lastPerformance: null })
      return
    }
    const lastPerformance = this.lastPerformance(entry.exerciseId, this.active?.id)
    const s = L.prefill(entry.sets.map(setValues), lastPerformance?.sets ?? [], L.fallbackSuggestion(entry.tracking, entry.movement))
    this.setUI({ lastPerformance, draft: { reps: s.reps, weight: s.weight, duration: s.duration, rir: s.rir } })
  }

  private resetTransient() {
    this.lastValidatedEntryId = null
    this.lastValidationAt = -Infinity
    this.clearUndo()
    this.ui = { ...this.ui, restPrompt: false, celebration: null }
  }

  private offerUndo(u: Undoable) {
    if (this.undoTimer) clearTimeout(this.undoTimer)
    this.ui = { ...this.ui, undoable: u }
    this.undoTimer = setTimeout(() => {
      if (this.ui.undoable?.token === u.token) this.setUI({ undoable: null })
    }, UNDO_MS)
  }

  private clearUndo() {
    if (this.undoTimer) clearTimeout(this.undoTimer)
    this.undoTimer = null
    this.ui = { ...this.ui, undoable: null }
  }

  private celebrate(c: Celebration) {
    if (this.celebrationTimer) clearTimeout(this.celebrationTimer)
    this.ui = { ...this.ui, celebration: c }
    this.celebrationTimer = setTimeout(() => {
      if (this.ui.celebration?.token === c.token) this.setUI({ celebration: null })
    }, 3500)
  }
}
