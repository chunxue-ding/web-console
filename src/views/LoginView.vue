<script setup lang="ts">
import InviteCodeForm from '@/components/auth/InviteCodeForm.vue'
import PasswordSignInForm from '@/components/auth/PasswordSignInForm.vue'
</script>

<template>
  <main class="login-page">
    <div class="login-page__sigil" aria-hidden="true" />
    <section class="login-page__panel">
      <div class="login-page__content">
        <div class="login-page__brand">
          <h1 class="login-page__title">CTHULHU</h1>
          <span>POKER</span>
        </div>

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
  overflow: hidden;
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 18px;
  background:
    linear-gradient(rgba(3, 7, 7, 0.1), rgba(3, 7, 7, 0.42)),
    url('@/assets/art/login-background-clean.png') center / cover no-repeat;

  &__sigil {
    position: absolute;
    width: min(78vw, 900px);
    aspect-ratio: 1;
    border: 2px solid rgba(137, 104, 58, 0.48);
    border-radius: 50%;
    box-shadow:
      inset 0 0 0 22px rgba(60, 43, 26, 0.25),
      inset 0 0 0 24px rgba(151, 116, 65, 0.3),
      inset 0 0 80px rgba(0, 0, 0, 0.9),
      0 0 60px rgba(0, 0, 0, 0.8);
    opacity: 0.85;

    &::before,
    &::after {
      position: absolute;
      inset: 10%;
      content: '';
      border: 1px solid rgba(170, 130, 74, 0.34);
      border-radius: 50%;
    }

    &::after {
      inset: 23%;
      border-style: dashed;
      transform: rotate(18deg);
    }
  }

  &__panel {
    position: relative;
    z-index: 1;
    width: 100%;
    max-width: 560px;
    min-height: min(900px, calc(100vh - 28px));
    padding: 88px 86px 58px;
    background: url('@/assets/art/login-panel-frame.png') center / 100% 100% no-repeat;
    filter: drop-shadow(0 18px 35px rgba(0, 0, 0, 0.78));
  }

  &__content {
    position: relative;
    z-index: 2;
  }

  &__brand {
    margin: 0 0 36px;
    text-align: center;
    transform: translateY(-10px);

    h1 {
      margin: 0;
      font-size: clamp(28px, 3.5vw, 40px);
      letter-spacing: 0.07em;
      line-height: 0.95;
      color: #e2d3b1;
      text-shadow:
        0 2px 0 #3f2d1e,
        0 0 10px rgba(213, 177, 109, 0.38);
    }

    span {
      display: block;
      margin-top: 6px;
      font-size: 18px;
      letter-spacing: 0.22em;
      color: #d2b98a;
    }
  }

  &__divider {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 20px 0 18px;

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
    margin: 17px 0 0;
    font-size: 13px;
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
    align-items: flex-start;
    overflow: auto;
    padding: 8px;
    background-position: 44% center;

    &__sigil {
      top: 80px;
      width: 150vw;
    }

    &__panel {
      min-height: 850px;
      padding: 80px 48px 52px;
      background-size: 116% 100%;
    }

    &__brand {
      margin-bottom: 30px;
    }
  }

  @media (max-width: 390px) {
    &__panel {
      padding-inline: 38px;
    }
  }
}
</style>
