import { useEffect, useState } from 'preact/hooks'
import { shouldKeepAwake } from './domain/logic'
import { setScreenAwake } from './services/device'
import { History } from './ui/history'
import { useStore } from './ui/hooks'
import { Library } from './ui/library'
import { SettingsSheet } from './ui/settings'
import { Stats } from './ui/stats'
import { ActiveWorkout, MiniRest, StartScreen } from './ui/workout'

type Tab = 'workout' | 'history' | 'stats' | 'exercises'

const TABS: { id: Tab; label: string; icon: string }[] = [
  { id: 'workout', label: 'Séance', icon: '🏋︎' },
  { id: 'history', label: 'Historique', icon: '🗓︎' },
  { id: 'stats', label: 'Stats', icon: '📈︎' },
  { id: 'exercises', label: 'Exercices', icon: '☰' },
]

export function App() {
  const store = useStore()
  const [tab, setTab] = useState<Tab>('workout')
  const [settings, setSettings] = useState(false)
  const active = !!store.active

  // Séance démarrée depuis un autre onglet (« Répéter ») : on y va.
  useEffect(() => { if (active) setTab('workout') }, [active])

  // Écran allumé : séance active + réglage + app visible ; réévalué à chaque retour au premier plan.
  useEffect(() => {
    const apply = () => void setScreenAwake(shouldKeepAwake(active, store.state.settings.keepScreenAwake, document.visibilityState === 'visible'))
    apply()
    document.addEventListener('visibilitychange', apply)
    return () => document.removeEventListener('visibilitychange', apply)
  }, [active, store.state.settings.keepScreenAwake])

  if (!store.loaded) return <div class="loading">GymTracker</div>

  return (
    <div class="app">
      <main class="content">
        {tab === 'workout' && (active ? <ActiveWorkout store={store} /> : <StartScreen store={store} onSettings={() => setSettings(true)} />)}
        {tab === 'history' && <History store={store} onRepeated={() => setTab('workout')} />}
        {tab === 'stats' && <Stats store={store} />}
        {tab === 'exercises' && <Library store={store} />}
      </main>
      {tab !== 'workout' && <div class="floating-rest"><MiniRest store={store} onTap={() => setTab('workout')} /></div>}
      <nav class="tabbar">
        {TABS.map((t) => (
          <button type="button" class={tab === t.id ? 'selected' : ''} aria-current={tab === t.id ? 'page' : undefined} onClick={() => setTab(t.id)}>
            <span class="tab-icon" aria-hidden="true">{t.icon}</span>
            <span>{t.label}</span>
          </button>
        ))}
      </nav>
      {settings && <SettingsSheet store={store} onClose={() => setSettings(false)} />}
    </div>
  )
}
