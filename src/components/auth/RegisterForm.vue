<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'

import { register } from '@/api/auth'
import { ApiError } from '@/api/http'
import GothicButton from '@/components/gothic/GothicButton.vue'
import GothicInput from '@/components/gothic/GothicInput.vue'
import { useAuthStore } from '@/stores/auth'
import { validEmail, validPassword } from '@/utils/validate'

const router = useRouter()
const auth = useAuthStore()

const form = reactive({ email: '', password: '', confirmPassword: '', inviteCode: '' })
const errors = reactive({ email: '', password: '', confirmPassword: '', inviteCode: '', form: '' })
const loading = ref(false)

async function submit(): Promise<void> {
  errors.email = validEmail(form.email) ? '' : '请输入正确的邮箱'
  errors.password = validPassword(form.password) ? '' : '密码至少 8 位'
  errors.confirmPassword = form.confirmPassword === form.password ? '' : '两次输入的密码不一致'
  errors.inviteCode = form.inviteCode.trim() === '' ? '请输入邀请码' : ''
  if (errors.email || errors.password || errors.confirmPassword || errors.inviteCode) return

  loading.value = true
  errors.form = ''
  try {
    const resp = await register(form.email.trim(), form.password, form.inviteCode.trim())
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
  <section class="register-form">
    <h2 class="register-form__title">Create your account</h2>

    <GothicInput v-model="form.email" art="register-email" label="EMAIL" placeholder="Email" :error="errors.email" />
    <GothicInput
      v-model="form.password"
      art="register-password"
      label="PASSWORD"
      type="password"
      placeholder="Password"
      :error="errors.password"
    />
    <GothicInput
      v-model="form.confirmPassword"
      art="register-confirm"
      label="CONFIRM PASSWORD"
      type="password"
      placeholder="Confirm Password"
      :error="errors.confirmPassword"
    />
    <GothicInput
      v-model="form.inviteCode"
      art="register-invite"
      label="INVITATION CODE"
      placeholder="Invitation Code"
      :error="errors.inviteCode"
    />

    <p v-if="errors.form" class="register-form__form-error">{{ errors.form }}</p>

    <GothicButton art="register" block :loading="loading" @click="submit">REGISTER</GothicButton>

    <p class="register-form__back">
      Already registered?
      <RouterLink to="/login">Go back to Sign In</RouterLink>
    </p>
  </section>
</template>

<style lang="scss" scoped>
.register-form {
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

  &__form-error {
    margin: 0 0 12px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }

  &__back {
    margin: clamp(24px, 3.6svh, 36px) 0 0;
    font-family: Georgia, 'Times New Roman', serif;
    font-size: clamp(13px, 1.05vw, 16px);
    text-align: center;
    color: #c8b294;
    text-shadow: 0 2px 3px #000;

    a {
      color: $gold;
      text-decoration: none;

      &:hover,
      &:focus-visible {
        color: $gold-bright;
        text-decoration: underline;
      }
    }
  }
}
</style>
