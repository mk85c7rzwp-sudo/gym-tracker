import preact from '@preact/preset-vite'
import { VitePWA } from 'vite-plugin-pwa'
import { defineConfig } from 'vitest/config'

// Publié sur GitHub Pages : https://mk85c7rzwp-sudo.github.io/gym-tracker/
const base = process.env.BASE_PATH ?? '/gym-tracker/'

export default defineConfig({
  base,
  plugins: [
    preact(),
    VitePWA({
      registerType: 'autoUpdate',
      injectRegister: 'auto',
      includeAssets: ['icon-180.png', 'icon-512.png'],
      manifest: {
        name: 'GymTracker',
        short_name: 'GymTracker',
        description: 'Suivi de musculation rapide, à une main, hors ligne.',
        lang: 'fr',
        start_url: base,
        scope: base,
        display: 'standalone',
        orientation: 'portrait',
        background_color: '#090A0D',
        theme_color: '#090A0D',
        icons: [
          { src: 'icon-192.png', sizes: '192x192', type: 'image/png' },
          { src: 'icon-512.png', sizes: '512x512', type: 'image/png' },
          { src: 'icon-512.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' },
        ],
      },
      workbox: { globPatterns: ['**/*.{js,css,html,png,svg,json}'], navigateFallback: `${base}index.html` },
    }),
  ],
  test: { environment: 'node', include: ['tests/**/*.test.ts'] },
})
