<script setup lang="ts">
import { onMounted, ref } from 'vue'

import { me } from '@/api/auth'
import FeatureCards from '@/components/home/FeatureCards.vue'
import HomeHeader from '@/components/home/HomeHeader.vue'
import HeroSection from '@/components/home/HeroSection.vue'
import SiteFooter from '@/components/home/SiteFooter.vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const loadError = ref('')

onMounted(async () => {
  try {
    const resp = await me()
    auth.setUser(resp.user)
  } catch {
    loadError.value = '用户信息加载失败，请刷新重试'
  }
})
</script>

<template>
  <div class="home-page">
    <HomeHeader />
    <p v-if="loadError" class="home-page__error" role="alert">{{ loadError }}</p>
    <HeroSection />
    <FeatureCards />
    <SiteFooter />
  </div>
</template>

<style lang="scss" scoped>
.home-page {
  min-height: 100vh;

  &__error {
    margin: 0;
    padding: 10px 24px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }
}
</style>
