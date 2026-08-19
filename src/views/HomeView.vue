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
  position: relative;
  min-height: 100vh;
  overflow: hidden;
  background:
    radial-gradient(70% 30% at 50% 30%, rgba(15, 44, 42, 0.25), transparent),
    #030a0a;
  border: 10px solid #050b0b;
  box-shadow: inset 0 0 0 1px #73552f;

  &::before {
    position: absolute;
    inset: 14px;
    z-index: 20;
    pointer-events: none;
    content: '';
    border: 1px solid rgba(140, 102, 53, 0.58);
  }

  &__error {
    margin: 0;
    padding: 10px 24px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }

  @media (max-width: 700px) {
    border-width: 4px;

    &::before {
      display: none;
    }
  }
}
</style>
