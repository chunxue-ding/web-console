<script setup lang="ts">
import cosmicArt from '@/assets/art/feature-cosmic.png'
import mythosArt from '@/assets/art/feature-mythos.png'
import sanityArt from '@/assets/art/feature-sanity.png'

interface Feature {
  title: string
  text: string
  image: string
}

const FEATURES: Feature[] = [
  {
    title: 'COSMIC HORROR POKER',
    text: 'Classic poker with a chilling twist. Eldritch events, rituals, and unstable realities.',
    image: cosmicArt,
  },
  {
    title: 'SANITY IS YOUR CURRENCY',
    text: 'Manage your Sanity. Lose it all, and the game may lose you.',
    image: sanityArt,
  },
  {
    title: 'UNVEIL THE MYTHOS',
    text: 'Discover forbidden lore and awaken powers beyond comprehension.',
    image: mythosArt,
  },
]
</script>

<template>
  <section class="features" aria-label="Game features">
    <article v-for="feature in FEATURES" :key="feature.title" class="features__card">
      <h2 class="features__title">{{ feature.title }}</h2>
      <img class="features__art" :src="feature.image" alt="" />
      <p class="features__text">{{ feature.text }}</p>
    </article>
  </section>
</template>

<style lang="scss" scoped>
.features {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  max-width: 1380px;
  padding: 12px 24px 34px;
  margin: 0 auto;

  @media (max-width: 860px) {
    grid-template-columns: 1fr;
  }

  &__card {
    position: relative;
    overflow: hidden;
    min-height: 280px;
    padding: 18px 24px 22px;
    text-align: center;
    background: linear-gradient(180deg, rgba(3, 15, 15, 0.94), rgba(3, 10, 10, 0.99));
    border: 2px solid #6e522e;
    border-radius: 2px;
    box-shadow: inset 0 0 0 3px rgba(7, 6, 4, 0.78), inset 0 0 30px #000;
    transition: border-color 0.2s, box-shadow 0.2s;

    &:hover {
      border-color: $gold;
      box-shadow: 0 0 14px rgba(212, 175, 55, 0.2);
    }
  }

  &__title {
    position: relative;
    z-index: 1;
    margin: 0 0 4px;
    font-size: 16px;
    letter-spacing: 0.14em;
    color: #d7bc87;
    text-shadow: 0 2px 5px #000;
  }

  &__art {
    display: block;
    width: 100%;
    height: 165px;
    margin: -4px auto -10px;
    object-fit: contain;
    filter: drop-shadow(0 8px 10px rgba(0, 0, 0, 0.8));
  }

  &__text {
    margin: 0;
    font-size: 13px;
    line-height: 1.45;
    color: #d8caa8;
  }
}
</style>
