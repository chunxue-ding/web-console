<script setup lang="ts">
import { ref } from 'vue'

import GothicButton from '@/components/gothic/GothicButton.vue'

const tip = ref(false)
</script>

<template>
  <section class="hero">
    <h1 class="hero__title">POKER IS NOT A<br />GAME OF CHANCE.</h1>
    <p class="hero__title hero__title--accent">IT'S A TEST OF SANITY.</p>
    <p class="hero__sub">
      “In the shadows of R'lyeh, every hand could be your last.<br />
      Will you fold, or will you bet your sanity?”
    </p>
    <GothicButton class="hero__cta" @click="tip = true">ENTER THE TABLE</GothicButton>
    <p v-if="tip" class="hero__tip" role="status">牌桌系统即将开放</p>
  </section>
</template>

<style lang="scss" scoped>
.hero {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 96px 24px 88px;
  text-align: center;
  background:
    radial-gradient(60% 50% at 50% 0%, rgba(91, 58, 142, 0.35) 0%, transparent 70%),
    radial-gradient(90% 60% at 50% 100%, rgba(20, 26, 34, 0.9) 0%, transparent 70%),
    linear-gradient(180deg, $page-bg 0%, #12100d 100%);

  &__title {
    margin: 0 0 10px;
    font-size: clamp(26px, 5vw, 44px);
    letter-spacing: 0.1em;
    line-height: 1.25;
    color: $cream;

    &--accent {
      color: $purple;
    }
  }

  &__sub {
    margin: 6px 0 30px;
    font-size: 14px;
    font-style: italic;
    line-height: 1.7;
    color: $text-muted;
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
}
</style>
