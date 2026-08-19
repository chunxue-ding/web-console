import { createApp } from 'vue'
import { createPinia } from 'pinia'

import App from './App.vue'
import router from './router'
import './styles/main.scss'

// 先 pinia 后 router：守卫里 useAuthStore() 依赖已安装的 pinia
createApp(App).use(createPinia()).use(router).mount('#app')
