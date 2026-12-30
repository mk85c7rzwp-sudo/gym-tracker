import { useState } from 'preact/hooks'
import * as F from '../domain/format'
import { groupByMonth } from '../domain/logic'
import type { Session } from '../domain/types'
import { setValues } from '../domain/types'
import type { AppStore } from '../store/store'
import { Confirm, Empty } from './components'
import { volume } from './workout'

const duration = (s: Session) => ((s.endedAt ?? s.startedAt) - s.startedAt) / 1000
const setCount = (s: Session) => s.entries.reduce((n, e) => n + e.sets.length, 0)

/** Onglet Historique : séances terminées par mois. */
export function History(props: { store: AppStore; onRepeated: () => void }) {
  const { store } = props
  const [openId, setOpenId] = useState<string | null>(null)
  const open = store.history.find((s) => s.id === openId)
  if (open) return <SessionDetail store={store} session={open} onBack={() => setOpenId(null)} onRepeated={props.onRepeated} />

  const groups = groupByMonth(store.history, (s) => s.startedAt)
  return (
    <div class="screen">
      <header class="topbar"><h1>Historique</h1></header>
      <div class="scroll padded">
        {groups.length === 0 && <Empty title="Aucune séance" text="Tes séances terminées apparaîtront ici." />}
        {groups.map((g) => (
          <>
            <p class="section-title">{F.monthYear(g.month)}</p>
            {g.items.map((s) => (
              <button type="button" class="list-row" onClick={() => setOpenId(s.id)}>
                <span class="grow">
                  <strong>{s.title}</strong>
                  <small class="muted">{F.fullDate(s.startedAt)}</small>
                  <small class="muted">⏱ {F.shortDuration(duration(s))} · {F.volumeString(volume(s.entries))} · {setCount(s)} séries</small>
                </span>
                <span class="muted">›</span>
              </button>
            ))}
          </>
        ))}
      </div>
    </div>
  )
}

function SessionDetail(props: { store: AppStore; session: Session; onBack: () => void; onRepeated: () => void }) {
  const { store, session } = props
  const [confirmDelete, setConfirmDelete] = useState(false)
  const reps = session.entries.reduce((n, e) => n + e.sets.reduce((r, s) => r + s.reps, 0), 0)
  return (
    <div class="screen">
      <header class="topbar">
        <button type="button" class="link" onClick={props.onBack}>‹ Historique</button>
        <button type="button" class="link" onClick={() => {
          const title = window.prompt('Nouveau titre de la séance', session.title)
          if (title) store.renameSession(session.id, title)
        }}>Renommer</button>
      </header>
      <div class="scroll padded">
        <h2 class="title">{session.title}</h2>
        <p class="muted">{F.fullDate(session.startedAt)}</p>
        <div class="tiles">
          <div class="tile"><small>Durée</small><span class="num">{F.shortDuration(duration(session))}</span></div>
          <div class="tile"><small>Volume total</small><span class="num">{F.volumeString(volume(session.entries))}</span></div>
          <div class="tile"><small>Séries</small><span class="num">{setCount(session)}</span></div>
          <div class="tile"><small>Répétitions</small><span class="num">{reps}</span></div>
        </div>
        {session.entries.map((e) => (
          <div class="card">
            <div class="row between"><strong>{e.name}</strong><span class="accent small">{F.volumeString(volume([e]))}</span></div>
            {e.sets.map((s, i) => (
              <div class="row between detail-set"><span class="muted">Série {i + 1}</span><span class="num">{F.components(setValues(s), e.tracking).join('  |  ')}</span></div>
            ))}
          </div>
        ))}
        <button type="button" class="link danger small" onClick={() => setConfirmDelete(true)}>Supprimer cette séance</button>
      </div>
      <div class="bottom-action">
        <button type="button" class="button primary" disabled={!!store.active} onClick={() => { if (store.repeatSession(session.id)) props.onRepeated() }}>
          {store.active ? 'Une séance est déjà en cours' : '↻ Répéter cette séance'}
        </button>
      </div>
      {confirmDelete && (
        <Confirm title="Supprimer cette séance ?" message="Cette action est définitive." onCancel={() => setConfirmDelete(false)}
          actions={[{ label: 'Supprimer', danger: true, onClick: () => { store.deleteSession(session.id); props.onBack() } }]} />
      )}
    </div>
  )
}
