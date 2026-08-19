import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) },
  },
  css: {
    preprocessorOptions: {
      // 每个样式块自动可用 $变量 与 mixin（_variables/_mixins 自身不会被注入，
      // 因为 sass 编译器从 @use 内部加载它们，不经过 vite 预处理）
      scss: {
        additionalData: `@use "@/styles/_variables" as *;\n@use "@/styles/_mixins" as *;\n`,
      },
    },
  },
  server: {
    port: 5173,
    proxy: {
      '/api': 'http://localhost:8888',
      '/game-api': {
        target: 'http://localhost:8890',
        ws: true,
        rewrite: (path) => path.replace(/^\/game-api/, '/api'),
      },
    },
  },
})
