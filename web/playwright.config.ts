import { defineConfig, devices } from '@playwright/test'

// Tests de bout en bout dans Chromium au format iPhone (viewport, tactile).
export default defineConfig({
  testDir: 'e2e',
  timeout: 60_000,
  use: {
    ...devices['iPhone 13'],
    browserName: 'chromium',
    baseURL: 'http://localhost:4173/gym-tracker/',
    launchOptions: process.env.CHROMIUM_PATH ? { executablePath: process.env.CHROMIUM_PATH } : {},
    serviceWorkers: 'block',
  },
  webServer: {
    command: 'npx vite preview --port 4173 --strictPort',
    url: 'http://localhost:4173/gym-tracker/',
    reuseExistingServer: true,
  },
})
