import type { ComponentChildren } from 'preact'
import { useEffect, useRef } from 'preact/hooks'
import { REPEAT_INITIAL_DELAY, repeatStage } from '../domain/logic'
import { RIR_VALUES, rirLabel } from '../domain/rir'
import { vibrate } from '../services/device'

/** Bouton qui se répète tant qu'il est maintenu, avec accélération. `action` reçoit le multiplicateur. */
export function RepeatButton(props: { action: (multiplier: number) => void; label: string; children: ComponentChildren; class?: string }) {
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null)
  const action = useRef(props.action)
  action.current = props.action

  const stop = () => {
    if (timer.current) clearTimeout(timer.current)
    timer.current = null
  }
  useEffect(() => stop, [])

  const start = (e: PointerEvent) => {
    e.preventDefault()
    stop()
    action.current(1)
    vibrate(5)
    let tick = 0
    const loop = () => {
      const stage = repeatStage(tick++)
      action.current(stage.multiplier)
      timer.current = setTimeout(loop, stage.interval)
    }
    timer.current = setTimeout(loop, REPEAT_INITIAL_DELAY)
  }

  return (
    <button
      type="button"
      class={`repeat ${props.class ?? ''}`}
      aria-label={props.label}
      onPointerDown={start}
      onPointerUp={stop}
      onPointerLeave={stop}
      onPointerCancel={stop}
      onContextMenu={(e) => e.preventDefault()}
      onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); action.current(1) } }}
    >
      {props.children}
    </button>
  )
}

/** [−] valeur [+] */
export function Stepper(props: { value: string; unit: string; onStep: (direction: number, multiplier: number) => void }) {
  return (
    <div class="stepper">
      <RepeatButton label={`Diminuer ${props.unit}`} action={(m) => props.onStep(-1, m)}>−</RepeatButton>
      <div class="stepper-value">
        <span class="num">{props.value}</span>
        <span class="unit">{props.unit}</span>
      </div>
      <RepeatButton label={`Augmenter ${props.unit}`} action={(m) => props.onStep(1, m)}>+</RepeatButton>
    </div>
  )
}

/** Pastilles RIR 0…5+ ; re-toucher la pastille sélectionnée efface (« RIR — »). */
export function RIRSelector(props: { value: number | null; onTap: (v: number) => void }) {
  return (
    <div class="rir" role="group" aria-label="RIR">
      <div class="rir-label">
        <span>RIR</span>
        <span class={props.value === null ? 'muted' : 'accent'}>{props.value === null ? '—' : rirLabel(props.value)}</span>
      </div>
      {RIR_VALUES.map((v) => (
        <button type="button" class={`rir-pill ${props.value === v ? 'selected' : ''}`} aria-pressed={props.value === v} onClick={() => props.onTap(v)}>
          {rirLabel(v)}
        </button>
      ))}
    </div>
  )
}

export function Chip(props: { label: string; selected?: boolean; onClick: () => void }) {
  return (
    <button type="button" class={`chip ${props.selected ? 'selected' : ''}`} aria-pressed={!!props.selected} onClick={props.onClick}>
      {props.label}
    </button>
  )
}

/** Panneau qui monte du bas de l'écran. */
export function Sheet(props: { title?: string; onClose: () => void; children: ComponentChildren; full?: boolean }) {
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') props.onClose() }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [props.onClose])
  return (
    <div class="sheet-backdrop" onClick={props.onClose}>
      <div class={`sheet ${props.full ? 'full' : ''}`} role="dialog" aria-modal="true" aria-label={props.title} onClick={(e) => e.stopPropagation()}>
        <div class="sheet-handle" />
        {props.title && (
          <div class="sheet-header">
            <h2>{props.title}</h2>
            <button type="button" class="link" onClick={props.onClose}>Fermer</button>
          </div>
        )}
        <div class="sheet-body">{props.children}</div>
      </div>
    </div>
  )
}

/** Confirmation en bas d'écran (actions destructives). */
export function Confirm(props: { title: string; message?: string; actions: { label: string; danger?: boolean; onClick: () => void }[]; onCancel: () => void }) {
  return (
    <div class="sheet-backdrop" onClick={props.onCancel}>
      <div class="confirm" role="alertdialog" aria-label={props.title} onClick={(e) => e.stopPropagation()}>
        <div class="confirm-box">
          <strong>{props.title}</strong>
          {props.message && <p>{props.message}</p>}
          {props.actions.map((a) => (
            <button type="button" class={`confirm-action ${a.danger ? 'danger' : ''}`} onClick={() => { a.onClick(); props.onCancel() }}>{a.label}</button>
          ))}
        </div>
        <button type="button" class="confirm-cancel" onClick={props.onCancel}>Annuler</button>
      </div>
    </div>
  )
}

export function Empty(props: { title: string; text?: string; children?: ComponentChildren }) {
  return (
    <div class="empty">
      <strong>{props.title}</strong>
      {props.text && <p>{props.text}</p>}
      {props.children}
    </div>
  )
}
