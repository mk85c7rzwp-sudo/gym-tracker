import { readFileSync } from 'node:fs'
import { describe, expect, it } from 'vitest'
import { CATALOG } from '../src/domain/catalog'
import * as F from '../src/domain/format'
import * as L from '../src/domain/logic'
import { rirApplicable, rirLabel, toggleRIR } from '../src/domain/rir'
import { EQUIPMENT_NAMES, MOVEMENT_NAMES, MUSCLES, TRACKING_NAMES, restLabel } from '../src/domain/types'

describe('bibliothèque', () => {
  it('contient les 281 exercices avec des identifiants uniques', () => {
    expect(CATALOG).toHaveLength(281)
    expect(new Set(CATALOG.map((d) => d.id)).size).toBe(281)
    for (const m of MUSCLES) expect(CATALOG.some((d) => d.primaryMuscle === m)).toBe(true)
  })

  it('a exactement les mêmes valeurs que GymCore (docs/EXERCISE_LIBRARY.md, générée depuis Swift)', () => {
    const doc = readFileSync(new URL('../../docs/EXERCISE_LIBRARY.md', import.meta.url), 'utf8')
    const rows = doc.split('\n').filter((l) => /\| `[a-z0-9-]+` \|$/.test(l))
    expect(rows).toHaveLength(281)
    for (const row of rows) {
      const cells = row.split(' | ').map((c) => c.replace(/^\| /, '').replace(/ \|$/, ''))
      const [name, , equipment, movement, tracking, rest, increment, unilateral] = cells
      const id = cells[cells.length - 1].replace(/`/g, '')
      const d = CATALOG.find((x) => x.id === id)!
      expect(d, id).toBeDefined()
      expect(d.name).toBe(name)
      expect(EQUIPMENT_NAMES[d.equipment]).toBe(equipment)
      expect(MOVEMENT_NAMES[d.movement]).toBe(movement)
      expect(TRACKING_NAMES[d.tracking], id).toBe(tracking)
      expect(restLabel(d.restSeconds), id).toBe(rest)
      if (increment !== '—') expect(F.withUnit(d.weightIncrement).replace('\u202f', ' '), id).toBe(increment)
      expect(d.isUnilateral, id).toBe(unilateral === 'oui')
    }
  })
})

describe('contrôles', () => {
  it('aligne la charge sur le pas sans dérive', () => {
    expect(L.stepWeight(80, 2.5, 1)).toBe(82.5)
    expect(L.stepWeight(81, 2.5, 1)).toBe(82.5)
    expect(L.stepWeight(81, 2.5, -1)).toBe(80)
    let w = 0
    for (let i = 0; i < 100; i++) w = L.stepWeight(w, 0.5, 1)
    expect(w).toBe(50)
    expect(L.stepWeight(0, 2.5, -1)).toBe(0)
  })
  it('borne reps et durées', () => {
    expect(L.stepReps(0, -1)).toBe(0)
    expect(L.stepDuration(32, 5, 1)).toBe(35)
    expect(L.stepDuration(32, 5, -1)).toBe(30)
    expect(L.durationStep('cardio')).toBe(60)
  })
  it('accélère quand on maintient', () => {
    expect(L.repeatStage(0).interval).toBeGreaterThan(L.repeatStage(10).interval)
    expect(L.repeatStage(40).multiplier).toBe(2)
    expect(L.repeatStage(100).multiplier).toBe(5)
  })
})

describe('préremplissage et RIR', () => {
  const fb = L.fallbackSuggestion('weightReps', 'horizontalPush')
  const v = (reps: number, weight: number, rir: number | null = null) => ({ reps, weight, duration: 0, rir, date: 0 })
  it('reprend la série précédente, RIR compris', () => {
    expect(L.prefill([v(8, 80, 2)], [], fb)).toEqual({ reps: 8, weight: 80, duration: 0, rir: 2 })
    expect(L.prefill([], [v(8, 80, 3), v(6, 80)], fb).rir).toBe(3)
    expect(L.prefill([], [], fb)).toEqual(fb)
  })
  it('gère les pastilles RIR', () => {
    expect(rirLabel(5)).toBe('5+')
    expect(toggleRIR(null, 2)).toBe(2)
    expect(toggleRIR(2, 2)).toBeNull()
    expect(rirApplicable('duration', 'core')).toBe(false)
    expect(rirApplicable('reps', 'mobility')).toBe(false)
    expect(rirApplicable('weightReps', 'squat')).toBe(true)
  })
})

describe('formats', () => {
  it('affiche les séries', () => {
    const s = { reps: 8, weight: 82.5, duration: 0, rir: 2, date: 0 }
    expect(F.components(s, 'weightReps')).toEqual(['8 reps', '82,5 kg', 'RIR 2'])
    expect(F.validationSummary(s, 'weightReps')).toBe('82,5 kg × 8 · RIR 2')
    expect(F.compact({ ...s, rir: 5 }, 'weightReps')).toBe('82,5 × 8 @5+')
    expect(F.compact({ ...s, weight: 0, rir: null }, 'bodyweightReps')).toBe('PDC × 8')
    expect(F.components({ ...s, duration: 45 }, 'duration')).toEqual(['0:45'])
    expect(F.clock(90)).toBe('1:30')
    expect(F.overtimeString(42)).toBe('+0:42')
    expect(F.volumeString(8440)).toBe('8,4 t')
    expect(F.shortDuration(64 * 60)).toBe('1 h 04')
  })
})

describe('records, titres, recherche, chrono', () => {
  const v = (reps: number, weight: number, date = 0) => ({ reps, weight, duration: 0, rir: null, date })
  it('détecte les records seulement avec un historique', () => {
    const kinds = L.applicableRecords('weightReps')
    expect(L.improvedRecords([], v(8, 200), kinds)).toEqual([])
    expect(L.improvedRecords([v(8, 80)], v(8, 82.5), kinds)).toEqual(['maxWeight', 'estimatedOneRepMax', 'maxSetVolume'])
  })
  it('titre les séances', () => {
    expect(L.sessionTitle(['Pectoraux', 'Pectoraux', 'Triceps', 'Épaules', 'Triceps'])).toBe('Pectoraux & Triceps')
    expect(L.sessionTitle([])).toBe(L.DEFAULT_TITLE)
  })
  it('cherche sans accents, avec alias', () => {
    expect(L.matchesSearch('developpe incline', 'Développé incliné (haltères)')).toBe(true)
    expect(L.matchesSearch('bench', 'Développé couché (barre)', ['bench press'])).toBe(true)
    expect(L.matchesSearch('squat', 'Développé couché (barre)', ['bench press'])).toBe(false)
  })
  it('gère le chrono : ±15 s, pause, dépassement', () => {
    const t0 = 1_000_000
    let r = L.startRest(90, 'Curl', t0)
    expect(L.remaining(r, t0 + 30_000)).toBe(60)
    r = L.addRest(r, 15, t0)
    expect(r.baseDuration).toBe(90)
    expect(L.remaining(r, t0)).toBe(105)
    r = L.togglePause(r, t0 + 5_000)
    expect(L.remaining(r, t0 + 500_000)).toBe(100)
    r = L.togglePause(r, t0 + 10_000)
    expect(L.overtime(r, t0 + 152_000)).toBe(42)
  })
  it('garde l’écran allumé seulement en séance', () => {
    expect(L.shouldKeepAwake(true, true, true)).toBe(true)
    expect(L.shouldKeepAwake(false, true, true)).toBe(false)
    expect(L.shouldKeepAwake(true, false, true)).toBe(false)
    expect(L.shouldKeepAwake(true, true, false)).toBe(false)
  })
})
