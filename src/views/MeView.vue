<script setup lang="ts">
import { onMounted } from 'vue'

import { login, me } from '@/api/auth'

// 临时探针：验证拦截器与错误映射，Task 7 重写本页时移除
onMounted(() => {
  login('probe@test.dev', 'wrong-password').catch((e) => {
    console.log('[probe] login ->', e.code, e.message)
  })
  me().catch((e) => {
    console.log('[probe] me ->', e.code, e.message)
  })
})
</script>

<template>
  <main class="me-placeholder"><h1>Me</h1></main>
</template>
