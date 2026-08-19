<script setup lang="ts">
import RegisterForm from '@/components/auth/RegisterForm.vue'
import GothicCard from '@/components/gothic/GothicCard.vue'
</script>

<template>
  <div class="register-page">
    <GothicCard class="register-page__card">
      <h1 class="register-page__title">CTHULHU POKER</h1>
      <RegisterForm />
    </GothicCard>
  </div>
</template>

<style lang="scss" scoped>
.register-page {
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
}
</style>
