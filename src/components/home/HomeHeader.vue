<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'

import { logout } from '@/api/auth'
import GothicButton from '@/components/gothic/GothicButton.vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const loading = ref(false)
const comingSoon = ref('')

const NAV_ITEMS = ['HOME', 'ABOUT', 'GAMEPLAY', 'LURE', 'NEWS', 'CONTACT'] as const

async function onLogout(): Promise<void> {
  loading.value = true
  try {
    await logout()
  } catch {
    // Even an expired server session should be cleared locally.
  } finally {
    auth.clear()
    loading.value = false
    void router.push('/login')
  }
}
</script>

<template>
  <header class="home-header">
    <nav class="home-header__nav" aria-label="Primary navigation">
      <button
        v-for="item in NAV_ITEMS"
        :key="item"
        type="button"
        class="home-header__link"
        @click="comingSoon = item"
      >
        {{ item }}
      </button>
    </nav>

    <div class="home-header__logo" aria-label="Cthulhu Poker">
      <span class="home-header__logo-main">CTHULHU</span>
      <span class="home-header__logo-sub">POKER</span>
    </div>

    <div class="home-header__user">
      <i class="home-header__avatar" :style="{ background: auth.user?.avatar_color || '#5b3a8e' }" />
      <span class="home-header__name">{{ auth.user?.name ?? '…' }}</span>
      <GothicButton variant="outline" :loading="loading" @click="onLogout">LOGOUT</GothicButton>
    </div>
  </header>
  <p v-if="comingSoon" class="home-header__tip" role="status">{{ comingSoon }} — 即将开放</p>
</template>

<style lang="scss" scoped>
.home-header {
  position: sticky;
  top: 0;
  z-index: 10;
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  gap: 16px;
  padding: 14px 28px;
  background: rgba(26, 22, 18, 0.92);
  border-bottom: 1px solid $gold-dim;
  backdrop-filter: blur(8px);

  &__nav {
    display: flex;
    flex-wrap: wrap;
    gap: 18px;
  }

  &__link {
    padding: 0;
    font: inherit;
    font-size: 12px;
    letter-spacing: 0.16em;
    color: $cream;
    background: none;
    border: 0;
    cursor: pointer;

    &:hover,
    &:focus-visible {
      color: $gold;
    }
  }

  &__logo {
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.1;

    &-main {
      font-size: 20px;
      letter-spacing: 0.2em;
      color: $gold;
      @include gold-glow(6px, 0.4);
    }

    &-sub {
      font-size: 11px;
      letter-spacing: 0.5em;
      color: $purple;
    }
  }

  &__user {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 10px;
  }

  &__avatar {
    flex: 0 0 auto;
    width: 14px;
    height: 14px;
    border: 1px solid $gold;
    border-radius: 50%;
  }

  &__name {
    max-width: 120px;
    overflow: hidden;
    font-size: 13px;
    color: $text-muted;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  @media (max-width: 900px) {
    grid-template-columns: 1fr auto;

    &__nav {
      display: none;
    }

    &__logo {
      align-items: flex-start;
    }
  }

  @media (max-width: 520px) {
    padding: 12px 16px;

    &__name {
      display: none;
    }
  }

  &__tip {
    position: fixed;
    top: 72px;
    left: 50%;
    z-index: 11;
    margin: 0;
    padding: 8px 18px;
    font-size: 13px;
    color: $gold;
    background: rgba(33, 28, 22, 0.95);
    border: 1px solid $gold-dim;
    border-radius: 4px;
    transform: translateX(-50%);
  }
}
</style>
