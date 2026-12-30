import { useMemo, useState } from 'preact/hooks'
import * as F from '../domain/format'
import * as L from '../domain/logic'
import type { SetValues, Tracking } from '../domain/types'
import { usesDuration, usesReps } from '../domain/types'
import type { AppStore } from '../store/store'
import { Empty } from './components'
import { volume } from './workout'

interface Point { date: number; value: number }

/** Courbe ou barres en SVG, sans bibliothèque. */
function Chart(props: { title: string; unit: string; points: Point[]; bars?: boolean; format?: (v: number) => string }) {
  const pts = props.points
  if (pts.length < 2) return null
  const W = 320, H = 140, P = 8
  const max = Math.max(...pts.map((p) => p.value))
  const min = props.bars ? 0 : Math.min(...pts.map((p) => p.value))
  const span = max - min || 1
  const x = (i: number) => P + (i * (W - 2 * P)) / (pts.length - 1)
  const y = (v: number) => H - P - ((v - min) * (H - 2 * P)) / span
  const fmt = props.format ?? ((v: number) => `${F.weightString(Math.round(v * 10) / 10)} ${props.unit}`)
  const first = pts[0].value, last = pts[pts.length - 1].value
  const change = first > 0 ? Math.round(((last - first) / first) * 100) : null
  return (
    <div class="card">
      <div class="row between">
        <strong>{props.title}</strong>
        <span class="small">{fmt(last)}{change !== null && <span class={change >= 0 ? 'success' : 'danger'}> {change >= 0 ? '+' : ''}{change} %</span>}</span>
      </div>
      <svg viewBox={`0 0 ${W} ${H}`} class="chart" role="img" aria-label={`${props.title} : de ${fmt(first)} à ${fmt(last)}`}>
        {props.bars
          ? pts.map((p, i) => {
              const bw = Math.max(4, (W - 2 * P) / pts.length - 4)
              const cx = P + (i + 0.5) * ((W - 2 * P) / pts.length)
              return <rect x={cx - bw / 2} y={y(p.value)} width={bw} height={H - P - y(p.value)} rx="3" class="bar" />
            })
          : (
            <>
              <polyline points={pts.map((p, i) => `${x(i)},${y(p.value)}`).join(' ')} class="line" />
              {pts.map((p, i) => <circle cx={x(i)} cy={y(p.value)} r="3.5" class="dot" />)}
            </>
          )}
      </svg>
      <div class="row between muted small"><span>{F.dayMonth(pts[0].date)}</span><span>{F.dayMonth(pts[pts.length - 1].date)}</span></div>
    </div>
  )
}

function seriesFor(history: { date: number; sets: SetValues[] }[], fn: (sets: SetValues[]) => number): Point[] {
  return history.map((h) => ({ date: h.date, value: fn(h.sets) })).filter((p) => p.value > 0)
}

/** Onglet Statistiques. */
export function Stats(props: { store: AppStore }) {
  const { store } = props
  const [mode, setMode] = useState<'exercise' | 'sessions'>('exercise')
  const done = useMemo(() => store.exercises.filter((x) => store.lastPerformedAt(x.id) !== null)
    .sort((a, b) => store.lastPerformedAt(b.id)! - store.lastPerformedAt(a.id)!), [store.state])
  const [selected, setSelected] = useState<string | null>(null)
  const exercise = done.find((x) => x.id === selected) ?? done[0]

  return (
    <div class="screen">
      <header class="topbar"><h1>Statistiques</h1></header>
      <div class="scroll padded">
        <div class="segmented">
          <button type="button" class={mode === 'exercise' ? 'selected' : ''} onClick={() => setMode('exercise')}>Exercice</button>
          <button type="button" class={mode === 'sessions' ? 'selected' : ''} onClick={() => setMode('sessions')}>Séances</button>
        </div>
        {mode === 'exercise' ? (
          done.length === 0 ? <Empty title="Pas encore de données" text="Termine une séance pour voir ta progression." /> : (
            <>
              <select class="select" value={exercise.id} onChange={(e) => setSelected((e.target as HTMLSelectElement).value)} aria-label="Exercice">
                {done.map((x) => <option value={x.id}>{x.name}</option>)}
              </select>
              <ExerciseStats store={store} exerciseId={exercise.id} tracking={exercise.tracking} />
            </>
          )
        ) : <SessionStats store={store} />}
      </div>
    </div>
  )
}

function ExerciseStats(props: { store: AppStore; exerciseId: string; tracking: Tracking }) {
  const t = props.tracking
  const history = props.store.exerciseHistory(props.exerciseId)
  const best = L.bests(props.store.allSetsOf(props.exerciseId), L.applicableRecords(t))
  const fmtRecord = (k: L.RecordKind, v: number) =>
    k === 'maxReps' ? `${v} reps` : k === 'longestDuration' ? F.clock(v) : k === 'maxSetVolume' ? F.volumeString(v) : F.withUnit(Math.round(v * 10) / 10)
  return (
    <>
      <div class="tiles">
        {L.applicableRecords(t).map((k) => (
          <div class="tile record"><small>🏆 {L.RECORD_TITLES[k]}</small><span class="num">{best[k] ? fmtRecord(k, best[k]!.value) : '—'}</span></div>
        ))}
      </div>
      {history.length < 2 && <p class="card muted">Encore une séance sur cet exercice pour afficher les courbes.</p>}
      {(t === 'weightReps' || t === 'weightDuration') && <Chart title="Charge max" unit="kg" points={seriesFor(history, (s) => Math.max(...s.map((x) => x.weight)))} />}
      {usesReps(t) && <Chart title="Meilleure série (reps)" unit="reps" points={seriesFor(history, (s) => Math.max(...s.map((x) => x.reps)))} format={(v) => `${v} reps`} />}
      {t === 'weightReps' && <Chart title="1RM estimé" unit="kg" points={seriesFor(history, (s) => Math.max(...s.map((x) => L.oneRepMax(x.weight, x.reps))))} />}
      {t === 'weightReps' && <Chart title="Volume sur l'exercice" unit="kg" bars points={seriesFor(history, (s) => s.reduce((v, x) => v + x.reps * x.weight, 0))} format={F.volumeString} />}
      {usesDuration(t) && <Chart title="Meilleure durée" unit="" points={seriesFor(history, (s) => Math.max(...s.map((x) => x.duration)))} format={F.clock} />}
    </>
  )
}

function SessionStats(props: { store: AppStore }) {
  const sessions = props.store.history
  if (sessions.length === 0) return <Empty title="Pas encore de séance" text="Termine une séance pour voir tes statistiques." />
  const now = new Date()
  const thisMonth = sessions.filter((s) => { const d = new Date(s.startedAt); return d.getMonth() === now.getMonth() && d.getFullYear() === now.getFullYear() }).length
  const avgDuration = sessions.reduce((t, s) => t + ((s.endedAt ?? s.startedAt) - s.startedAt) / 1000, 0) / sessions.length
  const avgVolume = sessions.reduce((t, s) => t + volume(s.entries), 0) / sessions.length
  const recent = [...sessions].slice(0, 20).reverse()
  return (
    <>
      <div class="tiles">
        <div class="tile"><small>Séances</small><span class="num">{sessions.length}</span></div>
        <div class="tile"><small>Ce mois-ci</small><span class="num">{thisMonth}</span></div>
        <div class="tile"><small>Durée moy.</small><span class="num">{F.shortDuration(avgDuration)}</span></div>
        <div class="tile"><small>Volume moy.</small><span class="num">{F.volumeString(avgVolume)}</span></div>
      </div>
      <Chart title="Volume total par séance" unit="kg" bars points={recent.map((s) => ({ date: s.startedAt, value: volume(s.entries) }))} format={F.volumeString} />
    </>
  )
}

