import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

const assetRevision = (process.env.WM_ASSET_REVISION || 'local').replace(/[^A-Za-z0-9_-]/g, '');

export default defineConfig({
  base: '/wealth-manager/',
  plugins: [react()],
  build: {
    rollupOptions: {
      output: {
        entryFileNames: `assets/[name]-[hash]-${assetRevision}.js`,
        chunkFileNames: `assets/[name]-[hash]-${assetRevision}.js`,
        assetFileNames: `assets/[name]-[hash]-${assetRevision}[extname]`,
      },
    },
  },
  server: {
    port: 5173,
    proxy: {
      '/api/v1/wealth-manager': 'http://127.0.0.1:5000',
      '/wealth-api': 'http://127.0.0.1:5000',
    },
  },
});
