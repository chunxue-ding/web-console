import type { AuthResp, CommonResp, MeResp } from './types'
import { get, post } from './http'

export function login(email: string, password: string): Promise<AuthResp> {
  return post<AuthResp>('/auth/login', { email, password })
}

export function inviteLogin(email: string, inviteCode: string): Promise<AuthResp> {
  return post<AuthResp>('/auth/invite-login', { email, invite_code: inviteCode })
}

export function register(email: string, password: string, inviteCode: string): Promise<AuthResp> {
  return post<AuthResp>('/auth/register', { email, password, invite_code: inviteCode })
}

export function logout(): Promise<CommonResp> {
  return post<CommonResp>('/auth/logout')
}

export function me(): Promise<MeResp> {
  return get<MeResp>('/users/me')
}
