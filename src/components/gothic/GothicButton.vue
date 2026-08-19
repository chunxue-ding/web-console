<script setup lang="ts">
withDefaults(
  defineProps<{
    variant?: 'solid' | 'outline'
    loading?: boolean
    disabled?: boolean
    block?: boolean
    art?: 'sign-in' | 'invite' | 'register'
  }>(),
  { variant: 'solid', loading: false, disabled: false, block: false, art: undefined },
)
</script>

<template>
  <button
    type="button"
    class="gothic-button"
    :class="[`is-${variant}`, art ? `is-art is-art-${art}` : '', { 'is-block': block }]"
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

  &.is-art {
    min-height: 0;
    aspect-ratio: 4.75 / 1;
    padding: 0;
    font-family: Georgia, 'Times New Roman', serif;
    font-size: clamp(20px, 1.8vw, 28px);
    font-weight: 500;
    color: #e5cf91;
    text-shadow:
      0 2px 2px #130a16,
      0 0 5px rgba(119, 72, 141, 0.7);
    background-color: transparent;
    background-position: center;
    background-size: 100% 100%;
    background-repeat: no-repeat;
    border: 0;
    box-shadow: 0 7px 14px rgba(0, 0, 0, 0.56);
    filter: brightness(0.94);
    transition: filter 180ms ease-out, transform 180ms ease-out;

    &::before,
    &::after {
      display: none;
    }

    &:hover:not(:disabled),
    &:focus-visible {
      filter: brightness(1.14);
      outline: 1px solid rgba(222, 181, 109, 0.76);
      outline-offset: 2px;
      transform: translateY(-1px);
    }

    &:active:not(:disabled) {
      transform: translateY(1px);
    }

    .gothic-button__spinner {
      position: absolute;
      z-index: 2;
      width: 22px;
      height: 22px;
      margin: 0;
      padding: 4px;
      background: rgba(12, 8, 16, 0.76);
      border-radius: 50%;
    }
  }

  &.is-art-sign-in {
    display: flex;
    width: 84%;
    margin-inline: auto;
    background-image: url('@/assets/login-source/login-submit-button.svg?v=3');
    background-size: 106% 112%;
  }

  &.is-art-invite {
    background-image: url('@/assets/login-source/button-invite.png');
  }

  &.is-art-register {
    display: flex;
    width: 84%;
    margin-inline: auto;
    background-image: url('@/assets/login-source/register-submit-button.svg?v=1');
    background-size: 116% 142%;
    clip-path: polygon(4% 0, 96% 0, 100% 14%, 100% 86%, 96% 100%, 4% 100%, 0 86%, 0 14%);
  }

}

@keyframes gothic-button-spin {
  to {
    transform: rotate(360deg);
  }
}
</style>
