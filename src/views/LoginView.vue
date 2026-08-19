<script setup lang="ts">
import PasswordSignInForm from '@/components/auth/PasswordSignInForm.vue'
</script>

<template>
  <main class="login-page">
    <h1 class="login-page__sr-title">CTHULHU POKER</h1>
    <section class="login-page__panel">
      <div class="login-page__content">
        <PasswordSignInForm />
      </div>
    </section>
  </main>
</template>

<style lang="scss" scoped>
.login-page {
  position: relative;
  overflow-x: hidden;
  overflow-y: auto;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  min-height: 100svh;
  padding: 36.4svh 0 28px;
  background: #020707 url('@/assets/login-source/login-background.svg') center top / cover no-repeat fixed;

  &__sr-title {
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

  &__panel {
    width: clamp(318px, max(24vw, 42.5svh), 470px);
  }

  &__content {
    position: relative;
    z-index: 2;
  }

  @media (max-width: 620px) {
    padding-top: 36.4svh;
    background-position: center top;

    &__panel {
      width: min(calc(100% - 44px), max(42.5svh, 318px));
    }
  }
}
</style>
