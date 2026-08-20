import axios, { AxiosError } from 'axios'

import { TOKEN_KEY } from '@/constants'

export type GameStatus = 'lobby' | 'playing' | 'round_complete' | 'finished'
export type GamePhase = 'white' | 'yellow' | 'orange' | 'red'

export interface PokerCard {
  rank: number
  suit: number
}

export interface PokerHand {
  category: number
  tiebreak: number[]
  cards: PokerCard[]
}

export interface GamePlayer {
  id: number
  name: string
  avatar_color: string
  is_bot?: boolean
  ready: boolean
  chip?: number
  confirmed: boolean
  hole_cards?: PokerCard[]
  best_hand?: PokerHand
  balance?: number | null
}

export interface GameRoom {
  code: string
  host_id: number
  max_players: number
  status: GameStatus
  phase?: GamePhase
  players: GamePlayer[]
  community_cards?: PokerCard[]
  vaults: number
  alarms: number
  round_succeeded?: boolean
  winner?: 'gang' | 'alarm'
  pot: number
  payout?: { total: number; each: number }
  version: number
}

interface RoomResponse {
  room: GameRoom
}

interface ErrorResponse {
  error?: string
  message?: string
}

const gameHttp = axios.create({
  baseURL: '/game-api/v1',
  timeout: 10_000,
})

gameHttp.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

function gameError(error: unknown): Error {
  if (!(error instanceof AxiosError)) return new Error('游戏服务异常，请稍后重试')
  if (!error.response) return new Error('无法连接游戏服务，请确认服务已启动')
  const data = error.response.data as ErrorResponse | undefined
  return new Error(data?.error || data?.message || `游戏服务返回 ${error.response.status}`)
}

export async function createRoom(maxPlayers: number): Promise<GameRoom> {
  try {
    const { data } = await gameHttp.post<RoomResponse>('/rooms', { max_players: maxPlayers })
    return data.room
  } catch (error) {
    throw gameError(error)
  }
}

export async function joinRoom(code: string): Promise<GameRoom> {
  try {
    const normalized = code.trim().toUpperCase()
    const { data } = await gameHttp.post<RoomResponse>(`/rooms/${encodeURIComponent(normalized)}/join`)
    return data.room
  } catch (error) {
    throw gameError(error)
  }
}

export async function getRoom(code: string): Promise<GameRoom> {
  try {
    const normalized = code.trim().toUpperCase()
    const { data } = await gameHttp.get<RoomResponse>(`/rooms/${encodeURIComponent(normalized)}`)
    return data.room
  } catch (error) {
    throw gameError(error)
  }
}

export function gameSocketUrl(): string {
  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  return `${protocol}//${window.location.host}/game-api/v1/ws`
}
