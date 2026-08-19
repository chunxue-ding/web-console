import { computed, ref } from 'vue'
import { defineStore } from 'pinia'

import type { UserInfo } from '@/api/types'
import { TOKEN_KEY, USER_KEY } from '@/constants'

function readUser(): UserInfo | null {
  try {
    const raw = localStorage.getItem(USER_KEY)
    return raw ? (JSON.parse(raw) as UserInfo) : null
  } catch {
    return null
  }
}

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string>(localStorage.getItem(TOKEN_KEY) ?? '')
  const user = ref<UserInfo | null>(readUser())
  const isLoggedIn = computed(() => token.value !== '')

  function setSession(t: string, u: UserInfo): void {
    token.value = t
    user.value = u
    localStorage.setItem(TOKEN_KEY, t)
    localStorage.setItem(USER_KEY, JSON.stringify(u))
  }

  function setUser(u: UserInfo): void {
    user.value = u
    localStorage.setItem(USER_KEY, JSON.stringify(u))
  }

  function clear(): void {
    token.value = ''
    user.value = null
    localStorage.removeItem(TOKEN_KEY)
    localStorage.removeItem(USER_KEY)
  }

  return { token, user, isLoggedIn, setSession, setUser, clear }
})
