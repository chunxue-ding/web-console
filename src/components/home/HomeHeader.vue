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

const NAV_ITEMS = ['HOME', 'ABOUT', 'GAMEPLAY', 'LORE', 'NEWS', 'CONTACT'] as const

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
    <i class="home-header__corner home-header__corner--left" aria-hidden="true" />
    <nav class="home-header__nav home-header__nav--left" aria-label="Primary navigation">
      <button
        v-for="item in NAV_ITEMS.slice(0, 3)"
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

    <div class="home-header__right">
      <nav class="home-header__nav home-header__nav--right" aria-label="Secondary navigation">
        <button
          v-for="item in NAV_ITEMS.slice(3)"
          :key="item"
          type="button"
          class="home-header__link"
          @click="comingSoon = item"
        >
          {{ item }}
        </button>
      </nav>
      <div class="home-header__user">
        <i class="home-header__avatar" :style="{ background: auth.user?.avatar_color || '#5b3a8e' }" />
        <span class="home-header__name">{{ auth.user?.name ?? '…' }}</span>
        <GothicButton variant="outline" :loading="loading" @click="onLogout">LOGOUT</GothicButton>
      </div>
    </div>
    <i class="home-header__corner home-header__corner--right" aria-hidden="true" />
  </header>
  <p v-if="comingSoon" class="home-header__tip" role="status">{{ comingSoon }} — 即将开放</p>
</template>

<style lang="scss" scoped>
.home-header {
  position: relative;
  top: 0;
  z-index: 10;
  display: grid;
  grid-template-columns: 1fr minmax(230px, 310px) 1fr;
  align-items: center;
  gap: 16px;
  min-height: 92px;
  padding: 12px 42px;
  background: linear-gradient(180deg, rgba(4, 10, 10, 0.98), rgba(5, 12, 12, 0.86));
  border-top: 1px solid #a47b40;
  border-bottom: 2px solid #77582f;
  box-shadow: inset 0 -5px 0 rgba(5, 5, 4, 0.7);

  &__nav {
    display: flex;
    flex-wrap: wrap;
    gap: 18px;

    &--right {
      justify-content: flex-end;
    }
  }

  &__link {
    padding: 0;
    font: inherit;
    font-size: 11px;
    letter-spacing: 0.15em;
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
    position: relative;
    z-index: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-height: 88px;
    margin: -12px 0;
    line-height: 1.05;
    background: url('@/assets/art/logo-plaque-frame.png') center / 150% 190% no-repeat;
    filter: drop-shadow(0 5px 10px rgba(0, 0, 0, 0.72));

    &-main {
      font-size: clamp(22px, 2.4vw, 34px);
      letter-spacing: 0.12em;
      color: #e0d2b2;
      @include gold-glow(6px, 0.4);
    }

    &-sub {
      font-size: 14px;
      letter-spacing: 0.38em;
      color: #c8aa75;
    }
  }

  &__right {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 18px;
  }

  &__user {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  &__avatar {
    flex: 0 0 auto;
    width: 14px;
    height: 14px;
    border: 1px solid $gold;
    border-radius: 50%;
    box-shadow: 0 0 8px currentColor;
  }

  &__name {
    max-width: 120px;
    overflow: hidden;
    font-size: 13px;
    color: $text-muted;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  &__corner {
    position: absolute;
    top: 13px;
    width: 36px;
    height: 36px;
    border: 1px solid #8d6838;
    border-radius: 50%;
    transform: rotate(45deg);

    &--left {
      left: 10px;
    }

    &--right {
      right: 10px;
    }
  }

  @media (max-width: 900px) {
    grid-template-columns: 1fr auto;
    padding-inline: 24px;

    &__nav {
      display: none;
    }

    &__logo {
      align-items: flex-start;
      background: none;
    }

    &__right {
      gap: 8px;
    }

    &__nav--right {
      display: none;
    }
  }

  @media (max-width: 520px) {
    padding: 12px 16px;

    &__name {
      display: none;
    }

    &__corner {
      display: none;
    }
  }

  &__tip {
    position: fixed;
    top: 96px;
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
