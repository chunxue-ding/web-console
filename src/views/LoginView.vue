<script setup lang="ts">
import InviteCodeForm from '@/components/auth/InviteCodeForm.vue'
import PasswordSignInForm from '@/components/auth/PasswordSignInForm.vue'
</script>

<template>
  <main class="login-page">
    <h1 class="login-page__sr-title">CTHULHU POKER</h1>
    <section class="login-page__panel">
      <div class="login-page__content">
        <PasswordSignInForm />

        <div class="login-page__divider" aria-hidden="true">
          <span /><i /><span />
        </div>

        <InviteCodeForm />

        <p class="login-page__register">
          <RouterLink to="/register">Register a new account</RouterLink>
        </p>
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
  padding: 23svh 0 18px;
  background: #020707 url('@/assets/login-source/background.png') center top / cover no-repeat fixed;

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
    width: min(32vw, 500px);
    min-width: 350px;
  }

  &__content {
    position: relative;
    z-index: 2;
  }

  &__divider {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 10px 0 9px;

    span {
      flex: 1;
      height: 1px;

      &:first-child {
        background: linear-gradient(90deg, transparent, $gold-dim);
      }

      &:last-child {
        background: linear-gradient(90deg, $gold-dim, transparent);
      }
    }

    i {
      width: 9px;
      height: 9px;
      background: #c79e58;
      box-shadow: 0 0 8px rgba(130, 67, 168, 0.7);
      transform: rotate(45deg);
    }
  }

  &__register {
    margin: 6px 0 0;
    font-size: 11px;
    text-align: center;

    a {
      font-style: italic;
      color: $text-muted;

      &:hover {
        color: $gold;
      }
    }
  }

  @media (max-width: 620px) {
    padding-top: 23svh;
    background-position: center top;

    &__panel {
      width: calc(100% - 64px);
      min-width: 0;
    }
  }

  @media (max-width: 390px) {
    &__panel {
      width: calc(100% - 48px);
    }
  }
}
</style>
