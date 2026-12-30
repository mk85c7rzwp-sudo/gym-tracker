// Capacités de l'appareil accessibles à une app web : écran allumé, son, vibration (Android uniquement).

let wakeLock: WakeLockSentinel | null = null

/** Garde l'écran allumé (Screen Wake Lock API). Sans effet si le navigateur ne la gère pas. */
export async function setScreenAwake(on: boolean) {
  try {
    if (on && !wakeLock && 'wakeLock' in navigator) {
      wakeLock = await navigator.wakeLock.request('screen')
      wakeLock.addEventListener('release', () => { wakeLock = null })
    } else if (!on && wakeLock) {
      await wakeLock.release()
      wakeLock = null
    }
  } catch {
    wakeLock = null
  }
}

export const isScreenAwake = () => wakeLock !== null
export const wakeLockSupported = () => typeof navigator !== 'undefined' && 'wakeLock' in navigator

let audio: AudioContext | null = null

/** À appeler lors d'un geste de l'utilisateur : iOS n'autorise le son qu'après une interaction. */
export function unlockAudio() {
  try {
    audio ??= new AudioContext()
    if (audio.state === 'suspended') void audio.resume()
  } catch {
    audio = null
  }
}

function tone(ctx: AudioContext, start: number, frequency: number, duration: number) {
  const osc = ctx.createOscillator()
  const gain = ctx.createGain()
  osc.type = 'sine'
  osc.frequency.value = frequency
  gain.gain.setValueAtTime(0.0001, start)
  gain.gain.exponentialRampToValueAtTime(0.6, start + 0.02)
  gain.gain.exponentialRampToValueAtTime(0.0001, start + duration)
  osc.connect(gain).connect(ctx.destination)
  osc.start(start)
  osc.stop(start + duration + 0.05)
}

/** Fin du repos : trois bips montants, bien audibles. */
export function playRestEnd() {
  try {
    unlockAudio()
    if (!audio) return
    const t = audio.currentTime + 0.05
    tone(audio, t, 880, 0.18)
    tone(audio, t + 0.25, 880, 0.18)
    tone(audio, t + 0.5, 1320, 0.35)
  } catch {
    // son indisponible : l'écran change quand même
  }
}

export function vibrate(pattern: number | number[]) {
  try {
    navigator.vibrate?.(pattern)
  } catch {
    // iPhone : pas de vibration pour les apps web
  }
}

/** Demande au navigateur de ne jamais effacer les données de l'app. */
export async function requestPersistentStorage(): Promise<boolean> {
  try {
    return (await navigator.storage?.persist?.()) ?? false
  } catch {
    return false
  }
}

export const isStandalone = () =>
  window.matchMedia?.('(display-mode: standalone)').matches || (navigator as Navigator & { standalone?: boolean }).standalone === true
