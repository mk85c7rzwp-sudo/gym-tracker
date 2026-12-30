import { useEffect, useState } from 'preact/hooks'
import { isStandalone, wakeLockSupported } from '../services/device'
import type { AppStore } from '../store/store'
import { Sheet } from './components'

/** Réglages, sauvegarde et installation. */
export function SettingsSheet(props: { store: AppStore; onClose: () => void }) {
  const { store } = props
  const s = store.state.settings
  const [persisted, setPersisted] = useState<boolean | null>(null)
  const [message, setMessage] = useState('')
  useEffect(() => { void navigator.storage?.persisted?.().then(setPersisted) }, [])

  function exportBackup() {
    const blob = new Blob([store.exportBackup()], { type: 'application/json' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `gymtracker-${new Date().toISOString().slice(0, 10)}.json`
    a.click()
    URL.revokeObjectURL(url)
  }

  function importBackup(e: Event) {
    const file = (e.target as HTMLInputElement).files?.[0]
    if (!file) return
    void file.text().then((text) => setMessage(store.importBackup(text) ? '✓ Sauvegarde restaurée.' : '✗ Fichier non reconnu.'))
  }

  const toggle = (label: string, on: boolean, onChange: (v: boolean) => void, help: string) => (
    <label class="toggle-row">
      <span class="grow"><strong>{label}</strong><small class="muted">{help}</small></span>
      <input type="checkbox" role="switch" checked={on} onChange={(e) => onChange((e.target as HTMLInputElement).checked)} />
    </label>
  )

  return (
    <Sheet title="Réglages" onClose={props.onClose} full>
      {toggle('Suivre le RIR', s.rirEnabled, (v) => store.updateSettings({ rirEnabled: v }), 'Pastilles 0 à 5+ sous les répétitions. Désactivé : masquées et non enregistrées.')}
      {toggle('Garder l’écran allumé', s.keepScreenAwake, (v) => store.updateSettings({ keepScreenAwake: v }),
        wakeLockSupported() ? 'Uniquement pendant une séance en cours.' : 'Non pris en charge par ce navigateur.')}
      {toggle('Son de fin de repos', s.sound, (v) => store.updateSettings({ sound: v }), 'Trois bips quand le repos se termine (app ouverte).')}

      <p class="section-title">Sauvegarde</p>
      <p class="muted small">Tes données sont enregistrées uniquement sur cet iPhone{persisted ? ', en stockage protégé' : ''}. Exporte une sauvegarde de temps en temps (Fichiers, AirDrop, mail).</p>
      <button type="button" class="button secondary" onClick={exportBackup}>⬇︎ Exporter une sauvegarde</button>
      <label class="button secondary file-button">
        ⬆︎ Restaurer une sauvegarde
        <input type="file" accept="application/json,.json" onChange={importBackup} />
      </label>
      {message && <p class="small">{message}</p>}

      {!isStandalone() && (
        <>
          <p class="section-title">Installer sur l’iPhone</p>
          <p class="muted small">Dans Safari : bouton Partager ⎋, puis « Sur l’écran d’accueil ». L’app s’ouvre alors en plein écran, fonctionne hors ligne et n’expire jamais.</p>
        </>
      )}
      <p class="muted small center">GymTracker · app web · {store.exercises.length} exercices</p>
    </Sheet>
  )
}
