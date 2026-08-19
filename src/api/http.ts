import axios, { AxiosError, type AxiosResponse } from 'axios'

import { TOKEN_KEY } from '@/constants'
import router from '@/router'
import { useAuthStore } from '@/stores/auth'

// 后端业务错误码 → 中文提示（spec §6，errs.go）
const ERR_MESSAGES: Record<number, string> = {
  100001: '输入格式有误，请检查',
  100002: '邀请码无效',
  100003: '该邮箱已注册',
  100004: '邮箱或密码错误',
  100005: '该账号未设置密码，请用邀请码登录',
  100006: '尝试过于频繁，请 10 分钟后再试',
  401: '登录已过期，请重新登录',
}

export class ApiError extends Error {
  code: number

  constructor(code: number, message: string) {
    super(message)
    this.code = code
  }
}

function msgFor(code: number, fallback: string): string {
  return ERR_MESSAGES[code] ?? (fallback || '服务异常，请稍后重试')
}

export const http = axios.create({
  baseURL: '/api/v1',
  timeout: 10_000,
})

http.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

http.interceptors.response.use(
  (resp: AxiosResponse) => {
    const data = resp.data as { code?: number; message?: string } | undefined
    // 后端约定：业务错误 = HTTP 200 + {code!=0, message}（user.go SetErrorHandler）
    if (data && typeof data === 'object' && typeof data.code === 'number' && data.code !== 0) {
      throw new ApiError(data.code, msgFor(data.code, data.message ?? ''))
    }
    return resp
  },
  (err: AxiosError<{ code?: number; message?: string }>) => {
    if (err.response?.status === 401) {
      // 未认证：清会话（clear 已同步清 store 与 localStorage）并回登录页
      useAuthStore().clear()
      if (router.currentRoute.value.path !== '/login') void router.push('/login')
      return Promise.reject(new ApiError(401, msgFor(401, err.response.data?.message ?? '')))
    }
    if (!err.response) {
      return Promise.reject(new ApiError(-1, '网络异常，请稍后重试'))
    }
    return Promise.reject(
      new ApiError(-1, msgFor(err.response.data?.code ?? -999, err.response.data?.message ?? '')),
    )
  },
)

// 类型化快捷方法：拦截器已保证 reject 的是 ApiError
export async function post<T>(url: string, body?: unknown): Promise<T> {
  const resp = await http.post(url, body)
  return resp.data as T
}

export async function get<T>(url: string): Promise<T> {
  const resp = await http.get(url)
  return resp.data as T
}
