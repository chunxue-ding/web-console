<script setup lang="ts">
withDefaults(
  defineProps<{
    variant?: 'solid' | 'outline'
    loading?: boolean
    disabled?: boolean
    block?: boolean
  }>(),
  { variant: 'solid', loading: false, disabled: false, block: false },
)
</script>

<template>
  <button
    type="button"
    class="gothic-button"
    :class="[`is-${variant}`, { 'is-block': block }]"
    :disabled="disabled || loading"
  >
    <span v-if="loading" class="gothic-button__spinner" aria-hidden="true" />
    <slot />
  </button>
</template>

<style lang="scss" scoped>
.gothic-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 12px 28px;
  font-family: inherit;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: $cream;
  background: linear-gradient(180deg, $purple, $purple-deep);
  border: 2px solid $gold;
  border-radius: 6px;
  cursor: pointer;
  transition: border-color 0.2s, box-shadow 0.2s;

  &:hover:not(:disabled) {
    border-color: $gold-bright;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.4);
  }

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  &.is-outline {
    background: transparent;
    color: $gold;
  }

  &.is-block {
    width: 100%;
  }

  &__spinner {
    width: 14px;
    height: 14px;
    margin-right: 8px;
    border: 2px solid rgba(242, 232, 207, 0.4);
    border-top-color: $cream;
    border-radius: 50%;
    animation: gothic-button-spin 0.8s linear infinite;
  }
}

@keyframes gothic-button-spin {
  to {
    transform: rotate(360deg);
  }
}
</style>
