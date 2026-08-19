<script setup lang="ts">
import { computed, ref } from 'vue'

const props = withDefaults(
  defineProps<{
    label?: string
    placeholder?: string
    type?: 'text' | 'password'
    error?: string
    art?:
      | 'email'
      | 'password'
      | 'invite'
      | 'register-email'
      | 'register-password'
      | 'register-confirm'
      | 'register-invite'
  }>(),
  { label: '', placeholder: '', type: 'text', error: '', art: undefined },
)

const model = defineModel<string>({ default: '' })
const showPwd = ref(false)
const fieldMark = computed(() => {
  if (props.type === 'password') return '♜'
  if (props.label.toLowerCase().includes('invitation')) return '✥'
  return '♙'
})
</script>

<template>
  <div class="gothic-input" :class="[{ 'is-error': !!error, 'is-art': !!art }, art ? `is-art-${art}` : '']">
    <label v-if="label" class="gothic-input__label">{{ label }}</label>
    <div class="gothic-input__box">
      <span class="gothic-input__mark" aria-hidden="true">{{ fieldMark }}</span>
      <input
        v-model="model"
        class="gothic-input__field"
        :type="type === 'password' ? (showPwd ? 'text' : 'password') : type"
        :placeholder="placeholder"
      />
      <button
        v-if="type === 'password'"
        type="button"
        class="gothic-input__eye"
        :aria-label="showPwd ? '隐藏密码' : '显示密码'"
        @click="showPwd = !showPwd"
      >
        <svg
          v-if="!showPwd"
          viewBox="0 0 24 24"
          width="18"
          height="18"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
          <circle cx="12" cy="12" r="3" />
        </svg>
        <svg
          v-else
          viewBox="0 0 24 24"
          width="18"
          height="18"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path
            d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"
          />
          <line x1="1" y1="1" x2="23" y2="23" />
        </svg>
      </button>
    </div>
    <p v-if="error" class="gothic-input__error">{{ error }}</p>
  </div>
</template>

<style lang="scss" scoped>
.gothic-input {
  margin-bottom: 14px;
  text-align: left;

  &__label {
    display: block;
    margin-bottom: 6px;
    font-size: 12px;
    letter-spacing: 0.18em;
    color: $gold;
  }

  &__box {
    display: flex;
    align-items: center;
    min-height: 48px;
    background:
      linear-gradient(rgba(232, 220, 200, 0.88), rgba(213, 196, 166, 0.94)),
      repeating-linear-gradient(135deg, rgba(76, 53, 28, 0.08) 0 2px, transparent 2px 5px);
    border: 2px solid #6f522d;
    border-radius: 2px;
    box-shadow:
      inset 0 0 0 2px rgba(245, 227, 191, 0.4),
      0 2px 0 #17110c,
      0 0 0 1px #b18a4d;
    @include focus-gold;
  }

  &__mark {
    display: grid;
    place-items: center;
    width: 42px;
    align-self: stretch;
    color: #2a2016;
    border-right: 1px solid rgba(75, 53, 29, 0.38);
    font-size: 18px;
  }

  &__field {
    flex: 1;
    width: 100%;
    padding: 11px 12px;
    border: none;
    outline: none;
    background: transparent;
    color: $input-text;
    font-family: inherit;
    font-size: 14px;

    &::placeholder {
      color: rgba(42, 36, 29, 0.62);
      font-style: italic;
    }
  }

  &__eye {
    display: flex;
    padding: 0 10px;
    border: none;
    background: none;
    color: $gold-dim;
    cursor: pointer;

    &:hover {
      color: $gold;
    }
  }

  &__error {
    margin: 4px 0 0;
    font-size: 12px;
    color: $error;
  }

  // 错误态边框覆盖 focus-gold（更高优先级，写在后面）
  &.is-error .gothic-input__box,
  &.is-error .gothic-input__box:focus-within {
    border-color: $error;
    box-shadow: none;
  }

  &.is-art {
    margin-bottom: clamp(20px, 2.85svh, 28px);

    .gothic-input__label {
      position: absolute;
      width: 1px;
      height: 1px;
      padding: 0;
      margin: -1px;
      overflow: hidden;
      clip: rect(0, 0, 0, 0);
      white-space: nowrap;
    }

    .gothic-input__box {
      position: relative;
      min-height: 0;
      aspect-ratio: 6.25 / 1;
      background-position: center;
      background-size: 100% 100%;
      background-repeat: no-repeat;
      border: 0;
      box-shadow: none;
    }

    .gothic-input__box:focus-within {
      filter: brightness(1.14) drop-shadow(0 0 4px rgba(218, 174, 102, 0.46));
      box-shadow: none;
    }

    .gothic-input__mark {
      flex: 0 0 17%;
      visibility: hidden;
      width: auto;
      border: 0;
    }

    .gothic-input__field {
      align-self: center;
      height: 58%;
      margin-right: 4%;
      padding: 5px 10px;
      font-family: Georgia, 'Times New Roman', serif;
      font-size: clamp(14px, 1.2vw, 19px);
      color: #d0baa0;
      background: transparent;
      border: 0;

      &::placeholder {
        color: rgba(208, 186, 160, 0.72);
        font-style: normal;
      }
    }

    .gothic-input__eye {
      align-self: stretch;
      width: 16%;
      margin-right: 2%;
      padding: 0;
      color: transparent;
    }

    .gothic-input__error {
      margin-top: 2px;
      font-size: 10px;
    }
  }

  &.is-art-email .gothic-input__box {
    background-image: url('@/assets/login-source/login-email-field.svg?v=3');
  }

  &.is-art-password .gothic-input__box {
    background-image: url('@/assets/login-source/login-password-field.svg?v=3');
    background-size: 107% 116%;
    clip-path: polygon(3% 0, 97% 0, 100% 12%, 100% 88%, 97% 100%, 3% 100%, 0 88%, 0 12%);
  }

  &.is-art-invite .gothic-input__box {
    background-image: url('@/assets/login-source/input-invite.png');
    background-size: 112% 285%;
  }

  &.is-art-register-email,
  &.is-art-register-password,
  &.is-art-register-confirm,
  &.is-art-register-invite {
    margin-bottom: clamp(10px, 1.7svh, 16px);
  }

  &.is-art-register-email .gothic-input__box {
    background-image: url('@/assets/login-source/register-email-field.svg?v=1');
  }

  &.is-art-register-password .gothic-input__box {
    background-image: url('@/assets/login-source/register-password-field.svg?v=1');
    background-size: 105% 116%;
    clip-path: polygon(2% 0, 98% 0, 100% 12%, 100% 88%, 98% 100%, 2% 100%, 0 88%, 0 12%);
  }

  &.is-art-register-confirm .gothic-input__box {
    background-image: url('@/assets/login-source/register-confirm-field.svg?v=1');
    background-size: 105% 116%;
    clip-path: polygon(2% 0, 98% 0, 100% 12%, 100% 88%, 98% 100%, 2% 100%, 0 88%, 0 12%);
  }

  &.is-art-register-invite .gothic-input__box {
    background-image: url('@/assets/login-source/register-invite-field.svg?v=1');
    background-size: 110% 132%;
    clip-path: polygon(4% 0, 96% 0, 100% 16%, 100% 84%, 96% 100%, 4% 100%, 0 84%, 0 16%);
  }

}
</style>
