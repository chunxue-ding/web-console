<script setup lang="ts">
import RegisterForm from '@/components/auth/RegisterForm.vue'
</script>

<template>
  <main class="register-page">
    <h1 class="register-page__title">CTHULHU POKER</h1>
    <section class="register-page__panel">
      <RegisterForm />
    </section>
  </main>
</template>

<style lang="scss" scoped>
.register-page {
  position: relative;
  overflow-x: hidden;
  overflow-y: auto;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  min-height: 100svh;
  padding: 25.8svh 0 30px;
  background: #020707 url('@/assets/login-source/register-background.svg') center top / cover no-repeat fixed;

  &__panel {
    width: clamp(318px, max(24vw, 42.5svh), 470px);
  }

  &__title {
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

  @media (max-width: 620px) {
    padding-top: 25.8svh;

    &__panel {
      width: min(calc(100% - 44px), max(42.5svh, 318px));
    }
  }
}
</style>
