<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'

import { login } from '@/api/auth'
import { ApiError } from '@/api/http'
import GothicButton from '@/components/gothic/GothicButton.vue'
import GothicInput from '@/components/gothic/GothicInput.vue'
import { useAuthStore } from '@/stores/auth'
import { validEmail } from '@/utils/validate'

const router = useRouter()
const auth = useAuthStore()

const form = reactive({ email: '', password: '' })
const errors = reactive({ email: '', password: '', form: '' })
const loading = ref(false)
const forgotTip = ref(false)

async function submit(): Promise<void> {
  errors.email = validEmail(form.email) ? '' : '请输入正确的邮箱'
  errors.password = form.password === '' ? '请输入密码' : ''
  if (errors.email || errors.password) return

  loading.value = true
  errors.form = ''
  try {
    const resp = await login(form.email.trim(), form.password)
    auth.setSession(resp.token, resp.user)
    void router.push('/home')
  } catch (e) {
    errors.form = e instanceof ApiError ? e.message : '服务异常，请稍后重试'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <section class="pwd-form">
    <h2 class="pwd-form__title">Email and password sign in</h2>

    <GothicInput v-model="form.email" art="email" label="EMAIL" placeholder="Email" :error="errors.email" />
    <GothicInput v-model="form.password" art="password" label="PASSWORD" type="password" placeholder="Password" :error="errors.password" />

    <div class="pwd-form__row">
      <a class="pwd-form__forgot" @click="forgotTip = true">Forgot your password?</a>
    </div>
    <p v-if="forgotTip" class="pwd-form__tip">功能暂未开放，请联系管理员重置</p>

    <p v-if="errors.form" class="pwd-form__form-error">{{ errors.form }}</p>

    <GothicButton art="sign-in" block :loading="loading" @click="submit">SIGN IN</GothicButton>

    <p class="pwd-form__register">
      <RouterLink to="/register">Register a new account</RouterLink>
    </p>
  </section>
</template>

<style lang="scss" scoped>
.pwd-form {
  &__title {
    position: absolute;
    width: 1px;
    height: 1px;
    padding: 0;
    margin: -1px;
    overflow: hidden;
    clip: rect(0, 0, 0, 0);
    white-space: nowrap;
    border: 0;
  }

  &__row {
    display: flex;
    justify-content: center;
    margin: clamp(29px, 3.9svh, 37px) 0 clamp(34px, 4.6svh, 43px);
  }

  &__forgot {
    font-family: Georgia, 'Times New Roman', serif;
    font-size: clamp(14px, 1.15vw, 18px);
    color: #c8b294;
    cursor: pointer;
    text-shadow: 0 2px 3px #000;

    &:hover {
      color: $gold;
    }
  }

  &__tip {
    margin: -18px 0 12px;
    font-size: 12px;
    text-align: center;
    color: $gold-dim;
  }

  &__form-error {
    margin: 0 0 12px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }

  &__register {
    margin: clamp(45px, 6.7svh, 66px) 0 0;
    font-family: Georgia, 'Times New Roman', serif;
    font-size: clamp(14px, 1.1vw, 17px);
    text-align: center;

    a {
      color: #c8b294;
      text-decoration: none;
      text-shadow: 0 2px 3px #000;

      &:hover,
      &:focus-visible {
        color: $gold;
        text-decoration: underline;
      }
    }
  }
}
</style>
