<script setup lang="ts">
interface Feature {
  title: string
  text: string
  icon: 'cards' | 'eye' | 'book'
}

const FEATURES: Feature[] = [
  {
    title: 'COSMIC HORROR POKER',
    text: 'Classic poker with a twisted twist—play against eldritch opponents and win (or lose) your mind.',
    icon: 'cards',
  },
  {
    title: 'SANITY IS YOUR CURRENCY',
    text: 'Manage your sanity, bluff your foes, and the game will test you.',
    icon: 'eye',
  },
  {
    title: 'UNVEIL THE MYTHOS',
    text: 'Discover hidden lore and ancient secrets as you play—every hand reveals a piece of the puzzle.',
    icon: 'book',
  },
]
</script>

<template>
  <section class="features" aria-label="Game features">
    <article v-for="feature in FEATURES" :key="feature.title" class="features__card">
      <span class="features__icon" aria-hidden="true">
        <svg
          v-if="feature.icon === 'cards'"
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <rect x="3" y="5" width="11" height="15" rx="1.5" />
          <path d="M16 3.5 21 5l-3 14" />
        </svg>
        <svg
          v-else-if="feature.icon === 'eye'"
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
          <circle cx="12" cy="12" r="3" />
        </svg>
        <svg
          v-else
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
          <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
        </svg>
      </span>
      <h2 class="features__title">{{ feature.title }}</h2>
      <p class="features__text">{{ feature.text }}</p>
    </article>
  </section>
</template>

<style lang="scss" scoped>
.features {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 24px;
  max-width: 1080px;
  padding: 56px 24px 72px;
  margin: 0 auto;

  @media (max-width: 860px) {
    grid-template-columns: 1fr;
  }

  &__card {
    padding: 30px 24px;
    text-align: center;
    background: rgba(42, 36, 29, 0.6);
    border: 1px solid $gold-dim;
    border-radius: 8px;
    transition: border-color 0.2s, box-shadow 0.2s;

    &:hover {
      border-color: $gold;
      box-shadow: 0 0 14px rgba(212, 175, 55, 0.2);
    }
  }

  &__icon {
    display: inline-flex;
    margin-bottom: 14px;
    color: $gold;
  }

  &__title {
    margin: 0 0 10px;
    font-size: 15px;
    letter-spacing: 0.14em;
    color: $gold;
  }

  &__text {
    margin: 0;
    font-size: 13px;
    line-height: 1.7;
    color: $text-muted;
  }
}
</style>
