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
    <h2 class="pwd-form__title">EMAIL &amp; PASSWORD SIGN IN</h2>

    <GothicInput v-model="form.email" art="email" label="EMAIL" placeholder="Email or Username" :error="errors.email" />
    <GothicInput v-model="form.password" art="password" label="PASSWORD" type="password" placeholder="Password" :error="errors.password" />

    <div class="pwd-form__row">
      <a class="pwd-form__forgot" @click="forgotTip = true">Forgot your password?</a>
    </div>
    <p v-if="forgotTip" class="pwd-form__tip">功能暂未开放，请联系管理员重置</p>

    <p v-if="errors.form" class="pwd-form__form-error">{{ errors.form }}</p>

    <GothicButton art="sign-in" block :loading="loading" @click="submit">SIGN IN</GothicButton>
  </section>
</template>

<style lang="scss" scoped>
.pwd-form {
  &__title {
    margin: 0 0 9px;
    font-size: 13px;
    font-weight: 600;
    letter-spacing: 0.14em;
    text-align: center;
    color: $gold;
    @include gold-glow(4px, 0.25);
  }

  &__row {
    display: flex;
    justify-content: flex-end;
    margin: -2px 0 5px;
  }

  &__forgot {
    font-size: 10px;
    font-style: italic;
    color: $text-muted;
    cursor: pointer;

    &:hover {
      color: $gold;
    }
  }

  &__tip {
    margin: 0 0 12px;
    font-size: 12px;
    text-align: right;
    color: $gold-dim;
  }

  &__form-error {
    margin: 0 0 12px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }
}
</style>
