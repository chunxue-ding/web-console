<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

import { logout, me } from '@/api/auth'
import homeCompleteArt from '@/assets/home-source/home-complete-rendered.png'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const loadError = ref('')
const logoutLoading = ref(false)
const comingSoon = ref('')

const NAV_ITEMS = ['HOME', 'ABOUT', 'GAMEPLAY', 'LORE', 'NEWS', 'CONTACT'] as const

onMounted(async () => {
  if (!auth.isLoggedIn) return

  try {
    const resp = await me()
    auth.setUser(resp.user)
  } catch {
    loadError.value = '用户信息加载失败，请刷新重试'
  }
})

async function onLogout(): Promise<void> {
  logoutLoading.value = true
  try {
    await logout()
  } catch {
    // Local session still needs to be cleared when the server session has expired.
  } finally {
    auth.clear()
    logoutLoading.value = false
    void router.push('/login')
  }
}
</script>

<template>
  <main class="home-page">
    <section class="home-page__canvas" aria-labelledby="home-title">
      <img class="home-page__art" :src="homeCompleteArt" alt="" />
      <h1 id="home-title" class="home-page__sr">CTHULHU POKER</h1>

      <nav class="home-page__nav" aria-label="Primary navigation">
        <button
          v-for="item in NAV_ITEMS"
          :key="item"
          type="button"
          class="home-page__nav-hit"
          :aria-label="item"
          @click="comingSoon = item"
        >
          {{ item }}
        </button>
      </nav>

      <RouterLink class="home-page__enter" to="/game" aria-label="Enter the table">
        ENTER THE TABLE
      </RouterLink>

      <div class="home-page__account">
        <i class="home-page__avatar" :style="{ background: auth.user?.avatar_color || '#5b3a8e' }" />
        <span class="home-page__name">{{ auth.user?.name ?? '' }}</span>
        <button type="button" class="home-page__logout" :disabled="logoutLoading" @click="onLogout">
          {{ logoutLoading ? '…' : 'LOGOUT' }}
        </button>
      </div>

      <p v-if="comingSoon" class="home-page__tip" role="status">{{ comingSoon }} — 即将开放</p>
      <p v-if="loadError" class="home-page__error" role="alert">{{ loadError }}</p>
    </section>
  </main>
</template>

<style lang="scss" scoped>
.home-page {
  display: flex;
  align-items: flex-start;
  justify-content: center;
  min-height: 100svh;
  overflow: auto;
  background: #020707;

  &__canvas {
    position: relative;
    flex: 0 0 auto;
    width: min(100vw, 177.68svh);
    aspect-ratio: 1672 / 941;
  }

  &__art {
    position: absolute;
    inset: 0;
    display: block;
    width: 100%;
    height: 100%;
    object-fit: fill;
    pointer-events: none;
  }

  &__sr {
    position: absolute;
    width: 1px;
    height: 1px;
    padding: 0;
    margin: -1px;
    overflow: hidden;
    clip: rect(0, 0, 0, 0);
    white-space: nowrap;
    border: 0;
  }

  &__nav-hit,
  &__enter {
    position: absolute;
    z-index: 2;
    overflow: hidden;
    padding: 0;
    color: transparent;
    text-decoration: none;
    background: transparent;
    border: 0;
    cursor: pointer;

    &:hover,
    &:focus-visible {
      outline: 1px solid rgba(225, 188, 119, 0.72);
      outline-offset: 2px;
      box-shadow: 0 0 12px rgba(125, 69, 155, 0.34);
    }
  }

  &__nav-hit {
    top: 2.8%;
    width: 7%;
    height: 5.5%;

    &:nth-child(1) { left: 8.9%; }
    &:nth-child(2) { left: 18.2%; }
    &:nth-child(3) { left: 27.2%; width: 9%; }
    &:nth-child(4) { left: 64.5%; }
    &:nth-child(5) { left: 73%; }
    &:nth-child(6) { left: 81%; width: 8%; }
  }

  &__enter {
    top: 52.5%;
    left: 9.5%;
    width: 17.2%;
    height: 7.6%;
  }

  &__account {
    position: absolute;
    top: 11.4%;
    right: 1.8%;
    z-index: 3;
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 4px 7px;
    font-size: clamp(8px, 0.72vw, 11px);
    color: #c8b894;
    background: rgba(2, 9, 9, 0.78);
    border: 1px solid rgba(154, 113, 59, 0.64);
  }

  &__avatar {
    width: 10px;
    height: 10px;
    border: 1px solid #c29a59;
    border-radius: 50%;
    box-shadow: 0 0 6px currentColor;
  }

  &__name {
    max-width: 90px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  &__logout {
    padding: 2px 6px;
    font: inherit;
    letter-spacing: 0.08em;
    color: #d8bd87;
    background: rgba(49, 25, 60, 0.72);
    border: 1px solid #876a3e;
    cursor: pointer;

    &:disabled {
      opacity: 0.6;
    }
  }

  &__tip,
  &__error {
    position: absolute;
    left: 50%;
    z-index: 4;
    margin: 0;
    padding: 7px 14px;
    font-size: 12px;
    background: rgba(17, 18, 15, 0.92);
    border: 1px solid #72552f;
    transform: translateX(-50%);
  }

  &__tip {
    top: 12%;
    color: $gold;
  }

  &__error {
    top: 17%;
    color: $error;
  }

  @media (max-width: 700px) {
    &__account {
      top: calc(100% + 10px);
      right: 10px;
    }

    &__name {
      display: none;
    }
  }
}
</style>
