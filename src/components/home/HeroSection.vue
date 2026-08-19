<script setup lang="ts">
import { ref } from 'vue'

import GothicButton from '@/components/gothic/GothicButton.vue'

const tip = ref(false)
</script>

<template>
  <section class="hero">
    <div class="hero__content">
      <h1 class="hero__title">POKER IS<br />NOT A GAME OF<br />CHANCE.</h1>
      <p class="hero__title hero__title--accent">IT'S A TEST OF<br />SANITY.</p>
      <p class="hero__sub">
        In the shadows of R'lyeh, every hand<br />
        deals more than cards. Will you bet your chips<br />
        or your mind?
      </p>
      <GothicButton class="hero__cta" @click="tip = true">ENTER THE TABLE</GothicButton>
      <p v-if="tip" class="hero__tip" role="status">牌桌系统即将开放</p>
    </div>
  </section>
</template>

<style lang="scss" scoped>
.hero {
  position: relative;
  display: flex;
  align-items: center;
  min-height: clamp(500px, 62vw, 690px);
  padding: 64px clamp(32px, 10vw, 165px) 82px;
  text-align: left;
  background:
    linear-gradient(90deg, rgba(2, 8, 9, 0.7) 0%, rgba(2, 8, 9, 0.16) 42%, transparent 68%),
    linear-gradient(0deg, rgba(1, 6, 7, 0.78), transparent 30%),
    url('@/assets/art/home-hero-clean.png') center / cover no-repeat;

  &__content {
    width: min(430px, 100%);
    margin-right: auto;
  }

  &__title {
    margin: 0 0 8px;
    font-size: clamp(34px, 4.1vw, 60px);
    letter-spacing: 0.035em;
    line-height: 0.98;
    color: #ddcfaf;
    text-shadow: 0 3px 0 #322417, 0 0 14px rgba(0, 0, 0, 0.85);

    &--accent {
      margin-top: 14px;
      color: #8e4ba8;
      text-shadow: 0 2px 0 #27142e, 0 0 10px rgba(85, 34, 111, 0.7);
    }
  }

  &__sub {
    margin: 22px 0 28px;
    font-size: 15px;
    line-height: 1.45;
    color: #ded0ae;
    text-shadow: 0 2px 8px #000;
  }

  &__cta {
    padding: 14px 40px;
    font-size: 15px;
  }

  &__tip {
    margin: 12px 0 0;
    font-size: 13px;
    color: $gold;
  }

  @media (max-width: 760px) {
    align-items: flex-end;
    min-height: 660px;
    padding: 250px 24px 54px;
    background-position: 61% center;

    &__content {
      padding: 22px;
      background: rgba(2, 8, 9, 0.68);
      border-left: 2px solid rgba(178, 137, 73, 0.7);
      backdrop-filter: blur(3px);
    }

    &__title {
      font-size: clamp(30px, 10vw, 46px);
    }
  }
}
</style>
