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

const form = reactive({ email: '', password: '', inviteCode: '' })
const errors = reactive({ email: '', password: '', inviteCode: '', form: '' })
const loading = ref(false)

async function submit(): Promise<void> {
  errors.email = validEmail(form.email) ? '' : '请输入正确的邮箱'
  errors.password = validPassword(form.password) ? '' : '密码至少 8 位'
  errors.inviteCode = form.inviteCode.trim() === '' ? '请输入邀请码' : ''
  if (errors.email || errors.password || errors.inviteCode) return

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
    <h2 class="register-form__title">CREATE YOUR ACCOUNT</h2>

    <GothicInput v-model="form.email" label="EMAIL" placeholder="Email" :error="errors.email" />
    <GothicInput
      v-model="form.password"
      label="PASSWORD"
      type="password"
      placeholder="At least 8 characters"
      :error="errors.password"
    />
    <GothicInput
      v-model="form.inviteCode"
      label="INVITATION CODE"
      placeholder="Invitation Code"
      :error="errors.inviteCode"
    />

    <p v-if="errors.form" class="register-form__form-error">{{ errors.form }}</p>

    <GothicButton block :loading="loading" @click="submit">REGISTER</GothicButton>

    <p class="register-form__back">
      Already registered?
      <RouterLink to="/login">Go back to Sign In</RouterLink>
    </p>
  </section>
</template>

<style lang="scss" scoped>
.register-form {
  &__title {
    margin: 0 0 18px;
    font-size: 15px;
    font-weight: 600;
    letter-spacing: 0.14em;
    text-align: center;
    color: $gold;
    @include gold-glow(4px, 0.25);
  }

  &__form-error {
    margin: 0 0 12px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }

  &__back {
    margin: 18px 0 0;
    font-size: 13px;
    text-align: center;

    a {
      font-style: italic;
      color: $text-muted;

      &:hover {
        color: $gold;
      }
    }
  }
}
</style>
