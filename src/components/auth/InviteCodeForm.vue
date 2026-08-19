<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'

import { inviteLogin } from '@/api/auth'
import { ApiError } from '@/api/http'
import GothicButton from '@/components/gothic/GothicButton.vue'
import GothicInput from '@/components/gothic/GothicInput.vue'
import { useAuthStore } from '@/stores/auth'
import { validEmail } from '@/utils/validate'

const router = useRouter()
const auth = useAuthStore()

const form = reactive({ email: '', inviteCode: '' })
const errors = reactive({ email: '', inviteCode: '', form: '' })
const loading = ref(false)

async function submit(): Promise<void> {
  errors.email = validEmail(form.email) ? '' : '请输入正确的邮箱'
  errors.inviteCode = form.inviteCode.trim() === '' ? '请输入邀请码' : ''
  if (errors.email || errors.inviteCode) return

  loading.value = true
  errors.form = ''
  try {
    const resp = await inviteLogin(form.email.trim(), form.inviteCode.trim())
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
  <section class="invite-form">
    <h2 class="invite-form__title">INVITATION CODE LOGIN</h2>

    <GothicInput v-model="form.email" art="email" label="EMAIL" placeholder="Email" :error="errors.email" />
    <GothicInput v-model="form.inviteCode" art="invite" label="INVITATION CODE" placeholder="Invitation Code" :error="errors.inviteCode" />

    <p v-if="errors.form" class="invite-form__form-error">{{ errors.form }}</p>

    <GothicButton art="invite" block :loading="loading" @click="submit">ENTER WITH INVITE</GothicButton>
  </section>
</template>

<style lang="scss" scoped>
.invite-form {
  &__title {
    margin: 0 0 9px;
    font-size: 13px;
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
}
</style>
