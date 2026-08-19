export interface UserInfo {
  id: number
  email: string
  name: string
  avatar_color: string
  has_password: boolean
}

export interface AuthResp {
  token: string
  user: UserInfo
  is_new_user: boolean
}

export interface MeResp {
  user: UserInfo
}

export interface CommonResp {
  code: number
  message: string
}
