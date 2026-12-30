import { createContext } from 'preact'
import { useContext, useEffect, useReducer, useState } from 'preact/hooks'
import type { AppStore } from '../store/store'

export const StoreContext = createContext<AppStore | null>(null)

/** Le store, avec un nouveau rendu à chaque changement. */
export function useStore(): AppStore {
  const store = useContext(StoreContext)!
  const [, force] = useReducer((x: number) => x + 1, 0)
  useEffect(() => {
    const unsubscribe = store.subscribe(() => force(0))
    force(0) // rattrape un changement survenu entre le rendu et l'abonnement
    return unsubscribe
  }, [store])
  return store
}

/** Heure courante, rafraîchie à l'intervalle donné (ms) tant que `active` est vrai. */
export function useNow(intervalMs: number, active = true): number {
  const [now, setNow] = useState(Date.now())
  useEffect(() => {
    if (!active) return
    setNow(Date.now())
    const id = setInterval(() => setNow(Date.now()), intervalMs)
    return () => clearInterval(id)
  }, [intervalMs, active])
  return now
}
