import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// During development the page runs on http://localhost:5173 and every request
// to /api/... is passed on (proxied) to the Express API on port 5000.
// So the browser talks to one address and no CORS setup is needed.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': process.env.API_URL || 'http://localhost:5000',
    },
  },
});
