<script setup lang="ts">
import { computed, ref, watch } from 'vue'

import type { PokerCard } from '@/api/game'

const props = defineProps<{
  card?: PokerCard
  hidden?: boolean
  compact?: boolean
}>()

const imageFailed = ref(false)
const symbols = ['♣', '♦', '♥', '♠'] as const

// src/assets/cards:card_r{0-3}_c{0-12}.png(r0=♠ r1=♥ r2=♦ r3=♣;c0=A … c12=K)+ back.png。
// 后端 Suit 0=♣ 1=♦ 2=♥ 3=♠ → r = 3 - suit;Rank 2-14(A=14)→ c = (rank - 1) % 13。
const cardImages = Object.fromEntries(
  Object.entries(import.meta.glob('@/assets/cards/*.png', { eager: true, import: 'default' })).map(
    ([path, url]) => [path.split('/').pop() as string, url as string],
  ),
) as Record<string, string>

const rankLabel = computed(() => {
  if (!props.card) return ''
  return ({ 11: 'J', 12: 'Q', 13: 'K', 14: 'A' } as Record<number, string>)[props.card.rank] ?? String(props.card.rank)
})

const assetUrl = computed(() => {
  if (props.hidden || !props.card) return cardImages['back.png']
  return cardImages[`card_r${3 - props.card.suit}_c${(props.card.rank - 1) % 13}.png`]
})

const isRed = computed(() => props.card?.suit === 1 || props.card?.suit === 2)

watch(() => [props.card?.rank, props.card?.suit, props.hidden], () => {
  imageFailed.value = false
})
</script>

<template>
  <div class="playing-card" :class="{ 'playing-card--compact': compact, 'playing-card--back': hidden || !card }">
    <img v-if="!imageFailed" :src="assetUrl" :alt="hidden || !card ? 'Hidden card' : `${rankLabel}${symbols[card.suit]}`" @error="imageFailed = true" />
    <div v-else class="playing-card__fallback" :class="{ 'playing-card__fallback--red': isRed }">
      <b>{{ rankLabel }}</b>
      <span>{{ card ? symbols[card.suit] : '✦' }}</span>
    </div>
  </div>
</template>

<style lang="scss" scoped>
.playing-card {
  width: clamp(64px, 7vw, 92px);
  aspect-ratio: 0.6;
  overflow: hidden;
  background: #d8c8a9;
  border: 1px solid #8e6c38;
  border-radius: 4px;
  box-shadow: 0 8px 16px rgba(0, 0, 0, 0.55), 0 0 0 1px rgba(231, 207, 155, 0.2);

  &--compact {
    width: 50px;
  }

  &--back {
    background: #1a0a2e;

    img {
      object-fit: contain;
    }
  }

  img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }

  &__fallback {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    height: 100%;
    font-family: Georgia, serif;
    color: #17150f;
    background:
      radial-gradient(circle at center, rgba(74, 103, 86, 0.25), transparent 48%),
      #d8c8a9;
    box-shadow: inset 0 0 0 4px #c3ad84, inset 0 0 0 5px #6d5634;

    b {
      font-size: 28px;
    }

    span {
      font-size: 30px;
    }

    &--red {
      color: #762d25;
    }
  }
}
</style>
