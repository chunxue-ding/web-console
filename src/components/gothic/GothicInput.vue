<script setup lang="ts">
import { ref } from 'vue'

withDefaults(
  defineProps<{
    label?: string
    placeholder?: string
    type?: 'text' | 'password'
    error?: string
  }>(),
  { label: '', placeholder: '', type: 'text', error: '' },
)

const model = defineModel<string>({ default: '' })
const showPwd = ref(false)
</script>

<template>
  <div class="gothic-input" :class="{ 'is-error': !!error }">
    <label v-if="label" class="gothic-input__label">{{ label }}</label>
    <div class="gothic-input__box">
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
    background: $input-bg;
    border: 1.5px solid $gold-dim;
    border-radius: 4px;
    @include focus-gold;
  }

  &__field {
    flex: 1;
    width: 100%;
    padding: 10px 12px;
    border: none;
    outline: none;
    background: transparent;
    color: $input-text;
    font-family: inherit;
    font-size: 14px;

    &::placeholder {
      color: rgba(42, 36, 29, 0.45);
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
}
</style>
