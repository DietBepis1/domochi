import react from '@vitejs/plugin-react'
import inertia from '@inertiajs/vite'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'
import RubyPlugin from 'vite-plugin-ruby'

export default defineConfig({
  plugins: [
    tailwindcss(),
    RubyPlugin(),
    inertia(),
    react(),
  ],
  server: {
    // In Docker, Rails (service `web`) proxies asset requests to this server as host `vite`.
    allowedHosts: ['vite', 'localhost'],
    // The browser connects for HMR directly via the port published in compose.yaml.
    hmr: { clientPort: 3036 },
  },
})
