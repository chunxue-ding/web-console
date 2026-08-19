<script setup lang="ts">
import GothicCard from '@/components/gothic/GothicCard.vue'
import InviteCodeForm from '@/components/auth/InviteCodeForm.vue'
import PasswordSignInForm from '@/components/auth/PasswordSignInForm.vue'
</script>

<template>
  <div class="login-page">
    <GothicCard class="login-page__card">
      <h1 class="login-page__title">CTHULHU POKER</h1>

      <PasswordSignInForm />

      <div class="login-page__divider" aria-hidden="true">
        <span /><i /><span />
      </div>

      <InviteCodeForm />

      <p class="login-page__register">
        <RouterLink to="/register">Register a new account →</RouterLink>
      </p>
    </GothicCard>
  </div>
</template>

<style lang="scss" scoped>
.login-page {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 24px;

  &__card {
    width: 100%;
    max-width: 420px;
  }

  &__title {
    margin: 0 0 26px;
    font-size: 32px;
    letter-spacing: 0.16em;
    text-align: center;
    color: $gold;
    @include gold-glow(8px, 0.45);
  }

  &__divider {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 22px 0;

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
      width: 8px;
      height: 8px;
      background: $gold;
      transform: rotate(45deg);
    }
  }

  &__register {
    margin: 18px 0 0;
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
}
</style>
