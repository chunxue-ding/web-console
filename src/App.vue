<script setup lang="ts">
import { ref } from 'vue'

import GothicButton from '@/components/gothic/GothicButton.vue'
import GothicCard from '@/components/gothic/GothicCard.vue'
import GothicInput from '@/components/gothic/GothicInput.vue'

const email = ref('')
const password = ref('')
const loading = ref(false)
</script>

<template>
  <div style="min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 24px">
    <GothicCard style="width: 100%; max-width: 420px">
      <!-- 内联 style 不能用 SCSS 变量（additionalData 只作用于样式块），颜色写死字面量 -->
      <h1 style="margin: 0 0 26px; text-align: center; color: #d4af37; letter-spacing: 0.16em">CTHULHU POKER</h1>
      <GothicInput v-model="email" label="Email" placeholder="Email or Username" />
      <GothicInput v-model="password" label="Password" type="password" placeholder="Password" error="示例错误提示" />
      <GothicButton block @click="loading = !loading">SIGN IN</GothicButton>
    </GothicCard>
  </div>
</template>
