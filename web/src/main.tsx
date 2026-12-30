import { render } from 'preact'
import { App } from './app'
import { requestPersistentStorage } from './services/device'
import { indexedDBPersistence } from './store/persistence'
import { AppStore } from './store/store'
import { StoreContext } from './ui/hooks'
import './styles.css'

const store = new AppStore(indexedDBPersistence())
const root = document.getElementById('app')!

function mount() {
  render(
    <StoreContext.Provider value={store}>
      <App />
    </StoreContext.Provider>,
    root,
  )
}

// L'interface n'est affichée qu'une fois les données chargées (aucun changement manqué).
store
  .load()
  .catch((error) => {
    console.error('Chargement des données impossible', error)
    root.textContent = 'Impossible de lire les données de GymTracker sur cet appareil.'
    throw error
  })
  .then(() => {
    mount()
    void requestPersistentStorage()
  })
