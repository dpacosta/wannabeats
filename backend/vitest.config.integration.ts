import { defineConfig } from 'vitest/config'
import path from 'path'

export default defineConfig({
  test: {
    globals: true,
    environment: 'node',
    testTimeout: 30000,
    setupFiles: [path.resolve(__dirname, 'test/integration/reflect-metadata-setup.ts')],
    include: ['test/integration/**/*.test.ts'],
    threads: false, // Run tests sequentially to avoid database deadlocks
    isolate: true,
  },
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src'),
    },
  },
  esbuild: {
    target: 'ES2022',
  },
})

