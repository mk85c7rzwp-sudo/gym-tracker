import type { AppState } from './state'

/** Stockage local : IndexedDB (une seule entrée « state »), sur l'appareil uniquement. */
export interface Persistence {
  load(): Promise<AppState | null>
  save(state: AppState): void
}

const DB = 'gymtracker'
const STORE = 'kv'

function open(): Promise<IDBDatabase> {
  return new Promise((resolve, reject) => {
    const req = indexedDB.open(DB, 1)
    req.onupgradeneeded = () => req.result.createObjectStore(STORE)
    req.onsuccess = () => resolve(req.result)
    req.onerror = () => reject(req.error)
  })
}

export function indexedDBPersistence(): Persistence {
  let dbPromise: Promise<IDBDatabase> | null = null
  const db = () => (dbPromise ??= open())
  let pending: AppState | null = null
  let writing = false

  async function flush() {
    if (writing || !pending) return
    writing = true
    const state = pending
    pending = null
    try {
      const d = await db()
      await new Promise<void>((resolve, reject) => {
        const tx = d.transaction(STORE, 'readwrite')
        tx.objectStore(STORE).put(state, 'state')
        tx.oncomplete = () => resolve()
        tx.onerror = () => reject(tx.error)
      })
    } catch (error) {
      console.error('Échec de la sauvegarde locale', error)
      pending ??= state
    } finally {
      writing = false
      if (pending) void flush()
    }
  }

  return {
    async load() {
      const d = await db()
      return new Promise((resolve, reject) => {
        const req = d.transaction(STORE, 'readonly').objectStore(STORE).get('state')
        req.onsuccess = () => resolve((req.result as AppState | undefined) ?? null)
        req.onerror = () => reject(req.error)
      })
    },
    save(state) {
      pending = state
      void flush()
    },
  }
}

export function memoryPersistence(initial: AppState | null = null): Persistence & { saved: AppState | null } {
  return {
    saved: initial,
    async load() { return this.saved },
    save(state) { this.saved = structuredClone(state) },
  }
}
