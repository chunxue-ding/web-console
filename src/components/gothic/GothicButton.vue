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
  position: relative;
  isolation: isolate;
  overflow: visible;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-height: 52px;
  padding: 12px 34px;
  font-family: inherit;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: $cream;
  background: linear-gradient(180deg, rgba(91, 58, 142, 0.94), rgba(46, 23, 68, 0.98));
  border: 1px solid #b89455;
  border-radius: 3px;
  box-shadow:
    inset 0 0 0 2px rgba(25, 13, 33, 0.82),
    inset 0 0 18px rgba(13, 5, 20, 0.7),
    0 3px 10px rgba(0, 0, 0, 0.55);
  cursor: pointer;
  transition: border-color 0.2s, box-shadow 0.2s;

  &::before,
  &::after {
    position: absolute;
    top: 50%;
    z-index: -1;
    width: 13px;
    height: 22px;
    content: '';
    background: #19120e;
    border: 1px solid #b89455;
    transform: translateY(-50%) rotate(45deg);
  }

  &::before {
    left: -7px;
  }

  &::after {
    right: -7px;
  }

  &:hover:not(:disabled) {
    border-color: $gold-bright;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.4);
  }

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  &.is-outline {
    min-height: 38px;
    padding: 7px 18px;
    background: rgba(9, 13, 13, 0.72);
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
