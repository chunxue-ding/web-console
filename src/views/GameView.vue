<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import {
  createRoom,
  gameSocketUrl,
  getRoom,
  joinRoom,
  type GamePlayer,
  type GameRoom,
  type PokerCard,
} from '@/api/game'
import GothicButton from '@/components/gothic/GothicButton.vue'
import PlayingCard from '@/components/game/PlayingCard.vue'
import { useAuthStore } from '@/stores/auth'

interface SocketEnvelope {
  type: 'state' | 'error'
  state?: GameRoom
  error?: string
}

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const room = ref<GameRoom | null>(null)
const joinCode = ref('')
const maxPlayers = ref(4)
const busy = ref(false)
const error = ref('')
const socketStatus = ref<'idle' | 'connecting' | 'online' | 'offline'>('idle')
let socket: WebSocket | null = null
let leaving = false

const currentPlayer = computed(() => room.value?.players.find((player) => player.id === auth.user?.id))
const isHost = computed(() => room.value?.host_id === auth.user?.id)
const allReady = computed(() => Boolean(room.value && room.value.players.length >= 3 && room.value.players.every((player) => player.ready)))
const claimedRanks = computed(() => new Set(room.value?.players.filter((player) => player.id !== auth.user?.id).map((player) => player.chip).filter(Boolean)))

const statusTitle = computed(() => {
  if (!room.value) return ''
  if (room.value.status === 'lobby') return 'ASSEMBLE THE CULT'
  if (room.value.status === 'round_complete') return room.value.round_succeeded ? 'THE VAULT OPENS' : 'THE ALARM SOUNDS'
  if (room.value.status === 'finished') return room.value.winner === 'gang' ? 'THE GANG PREVAILS' : 'THE CITY AWAKENS'
  return ({ white: 'THE WHITE PHASE', yellow: 'THE YELLOW PHASE', orange: 'THE ORANGE PHASE', red: 'THE RED PHASE' } as const)[room.value.phase ?? 'white']
})

const handNames = ['HIGH CARD', 'ONE PAIR', 'TWO PAIR', 'THREE OF A KIND', 'STRAIGHT', 'FLUSH', 'FULL HOUSE', 'FOUR OF A KIND', 'STRAIGHT FLUSH']

function messageOf(reason: unknown): string {
  return reason instanceof Error ? reason.message : '操作失败，请稍后重试'
}

function setRoom(nextRoom: GameRoom): void {
  if (!room.value || nextRoom.version >= room.value.version) room.value = nextRoom
}

function connectSocket(code: string): void {
  socket?.close()
  socketStatus.value = 'connecting'
  const nextSocket = new WebSocket(gameSocketUrl())
  socket = nextSocket

  nextSocket.addEventListener('open', () => {
    socketStatus.value = 'online'
    nextSocket.send(JSON.stringify({ type: 'authenticate', token: auth.token, room_code: code }))
  })
  nextSocket.addEventListener('message', (event) => {
    try {
      const message = JSON.parse(String(event.data)) as SocketEnvelope
      if (message.type === 'state' && message.state) setRoom(message.state)
      if (message.type === 'error') error.value = message.error || '游戏指令执行失败'
    } catch {
      error.value = '收到无法识别的游戏状态'
    }
  })
  nextSocket.addEventListener('close', () => {
    if (!leaving && socket === nextSocket) socketStatus.value = 'offline'
  })
  nextSocket.addEventListener('error', () => {
    error.value = '实时连接中断，请重新连接'
  })
}

async function enterRoom(nextRoom: GameRoom): Promise<void> {
  setRoom(nextRoom)
  await router.replace({ name: 'game', query: { room: nextRoom.code } })
  connectSocket(nextRoom.code)
}

async function onCreate(): Promise<void> {
  busy.value = true
  error.value = ''
  try {
    await enterRoom(await createRoom(maxPlayers.value))
  } catch (reason) {
    error.value = messageOf(reason)
  } finally {
    busy.value = false
  }
}

async function onJoin(): Promise<void> {
  if (!joinCode.value.trim()) {
    error.value = '请输入房间码'
    return
  }
  busy.value = true
  error.value = ''
  try {
    await enterRoom(await joinRoom(joinCode.value))
  } catch (reason) {
    error.value = messageOf(reason)
  } finally {
    busy.value = false
  }
}

function sendCommand(type: string, payload: Record<string, unknown> = {}): void {
  error.value = ''
  if (!socket || socket.readyState !== WebSocket.OPEN) {
    error.value = '实时连接尚未建立，请重新连接'
    return
  }
  socket.send(JSON.stringify({ type, ...payload }))
}

function leaveTable(): void {
  leaving = true
  socket?.close()
  socket = null
  room.value = null
  socketStatus.value = 'idle'
  error.value = ''
  leaving = false
  void router.replace({ name: 'game' })
}

function playerCards(player: GamePlayer): PokerCard[] {
  return player.hole_cards ?? []
}

onMounted(async () => {
  const code = typeof route.query.room === 'string' ? route.query.room.trim().toUpperCase() : ''
  if (!code) return
  busy.value = true
  try {
    await enterRoom(await getRoom(code))
  } catch (reason) {
    error.value = messageOf(reason)
    await router.replace({ name: 'game' })
  } finally {
    busy.value = false
  }
})

onUnmounted(() => {
  leaving = true
  socket?.close()
})
</script>

<template>
  <main class="game-page">
    <header class="game-header">
      <RouterLink class="game-header__back" to="/home">← RETURN TO R'LYEH</RouterLink>
      <div class="game-header__brand"><b>CTHULHU</b><span>POKER</span></div>
      <div v-if="room" class="game-header__room">
        ROOM <strong>{{ room.code }}</strong>
        <i :class="`is-${socketStatus}`" :title="socketStatus" />
      </div>
    </header>

    <p v-if="error" class="game-error" role="alert">
      {{ error }}
      <button v-if="room && socketStatus === 'offline'" type="button" @click="connectSocket(room.code)">RECONNECT</button>
    </p>

    <section v-if="!room" class="gate">
      <p class="eyebrow">THE TABLE AWAITS</p>
      <h1>ENTER THE<br /><em>FORBIDDEN GAME</em></h1>
      <p class="gate__copy">Gather three to six players. Claim your rank, trust your hand, and keep the alarm silent.</p>

      <div class="gate__choices">
        <article class="gate-card">
          <span class="gate-card__number">I</span>
          <h2>CREATE A ROOM</h2>
          <p>Open a private table and invite your fellow investigators.</p>
          <label>
            PLAYERS
            <select v-model.number="maxPlayers">
              <option v-for="count in [3, 4, 5, 6]" :key="count" :value="count">{{ count }}</option>
            </select>
          </label>
          <GothicButton :loading="busy" block @click="onCreate">OPEN THE TABLE</GothicButton>
        </article>

        <div class="gate__or">OR</div>

        <article class="gate-card">
          <span class="gate-card__number">II</span>
          <h2>JOIN A ROOM</h2>
          <p>Enter the six-character sigil shared by the room host.</p>
          <label>
            ROOM CODE
            <input v-model="joinCode" maxlength="6" autocomplete="off" placeholder="ABC123" @keyup.enter="onJoin" />
          </label>
          <GothicButton :loading="busy" block @click="onJoin">CROSS THE THRESHOLD</GothicButton>
        </article>
      </div>
    </section>

    <section v-else class="table-room">
      <div class="table-room__heading">
        <p class="eyebrow">{{ room.status === 'lobby' ? `${room.players.length} OF ${room.max_players} SUMMONED` : `ROUND ${room.version}` }}</p>
        <h1>{{ statusTitle }}</h1>
        <button type="button" class="text-button" @click="leaveTable">LEAVE TABLE</button>
      </div>

      <div class="scoreboard" aria-label="Game score">
        <div><span>VAULTS</span><b>{{ room.vaults }}</b><small>◆ ◆ ◆</small></div>
        <i />
        <div><span>ALARMS</span><b>{{ room.alarms }}</b><small>▲ ▲ ▲</small></div>
      </div>

      <div class="players">
        <article
          v-for="player in room.players"
          :key="player.id"
          class="player"
          :class="{ 'player--me': player.id === auth.user?.id, 'player--confirmed': player.confirmed }"
        >
          <div class="player__identity">
            <i :style="{ background: player.avatar_color || '#5b3a8e' }" />
            <div><b>{{ player.name }}</b><span>{{ player.is_bot ? 'BOT' : player.id === room.host_id ? 'HOST' : player.id === auth.user?.id ? 'YOU' : 'PLAYER' }}</span></div>
          </div>
          <button
            v-if="room.status === 'lobby' && isHost && player.is_bot"
            type="button"
            class="player__remove"
            title="Remove bot"
            @click="sendCommand('remove_bot', { player_id: player.id })"
          >×</button>
          <div v-if="room.status !== 'lobby'" class="player__cards">
            <template v-if="playerCards(player).length">
              <PlayingCard v-for="(card, index) in playerCards(player)" :key="index" :card="card" compact />
            </template>
            <template v-else>
              <PlayingCard v-for="index in 2" :key="index" hidden compact />
            </template>
          </div>
          <p v-if="player.best_hand" class="player__hand">{{ handNames[player.best_hand.category] }}</p>
          <span v-if="room.status === 'lobby'" class="player__state" :class="{ 'is-ready': player.ready }">{{ player.ready ? 'READY' : 'WAITING' }}</span>
          <span v-else-if="player.chip" class="player__chip">{{ player.chip }}</span>
          <span v-if="player.confirmed" class="player__seal">CONFIRMED</span>
        </article>
        <article v-for="seat in room.max_players - room.players.length" :key="`seat-${seat}`" class="player player--empty">
          <span>EMPTY SEAT</span>
        </article>
      </div>

      <div v-if="room.status !== 'lobby'" class="game-table">
        <div class="game-table__felt">
          <p>COMMUNITY</p>
          <div class="community-cards">
            <PlayingCard v-for="(card, index) in room.community_cards" :key="`${card.rank}-${card.suit}`" :card="card" />
            <div v-for="slot in 5 - (room.community_cards?.length ?? 0)" :key="`slot-${slot}`" class="card-slot">✦</div>
          </div>
          <p v-if="room.status === 'playing'" class="game-table__instruction">Choose the rank your hand will hold when the final card is revealed.</p>
          <p v-else class="game-table__result">{{ room.round_succeeded ? '+1 VAULT — THE ORDER HELD' : '+1 ALARM — THE ORDER BROKE' }}</p>
        </div>
      </div>

      <div class="actions">
        <template v-if="room.status === 'lobby'">
          <p>Share room code <strong>{{ room.code }}</strong>. Every player must be ready before the host can begin.</p>
          <GothicButton
            variant="outline"
            @click="sendCommand('set_ready', { ready: !currentPlayer?.ready })"
          >
            {{ currentPlayer?.ready ? 'CANCEL READY' : 'I AM READY' }}
          </GothicButton>
          <GothicButton
            v-if="isHost && room.players.length < room.max_players"
            variant="outline"
            @click="sendCommand('add_bot')"
          >ADD BOT</GothicButton>
          <GothicButton v-if="isHost" :disabled="!allReady" @click="sendCommand('start_game')">BEGIN THE RITUAL</GothicButton>
        </template>

        <template v-else-if="room.status === 'playing'">
          <p>CLAIM YOUR RANK</p>
          <div class="chips">
            <button
              v-for="rank in room.players.length"
              :key="rank"
              type="button"
              :class="{ 'is-selected': currentPlayer?.chip === rank }"
              :disabled="claimedRanks.has(rank)"
              @click="sendCommand('claim_chip', { rank })"
            >{{ rank }}</button>
          </div>
          <GothicButton :disabled="!currentPlayer?.chip || currentPlayer.confirmed" @click="sendCommand('confirm_phase')">
            {{ currentPlayer?.confirmed ? 'AWAITING THE OTHERS' : 'SEAL THE CHOICE' }}
          </GothicButton>
        </template>

        <template v-else-if="room.status === 'round_complete'">
          <p>{{ room.round_succeeded ? 'The hands rose in perfect order.' : 'The order of hands was broken.' }}</p>
          <GothicButton v-if="isHost" @click="sendCommand('next_round')">DEAL THE NEXT ROUND</GothicButton>
          <p v-else>Waiting for the host to deal again…</p>
        </template>

        <template v-else>
          <p>{{ room.winner === 'gang' ? 'Three vaults opened. The gang has won.' : 'Three alarms sounded. The city has won.' }}</p>
          <GothicButton @click="leaveTable">RETURN TO THE GATE</GothicButton>
        </template>
      </div>
    </section>
  </main>
</template>

<style lang="scss" scoped>
.game-page {
  min-height: 100vh;
  padding-bottom: 64px;
  color: #d8c9aa;
  background:
    radial-gradient(circle at 50% 48%, rgba(30, 76, 67, 0.45), transparent 36%),
    linear-gradient(rgba(2, 8, 8, 0.88), rgba(2, 6, 7, 0.97)),
    url('@/assets/art/login-background-clean.png') center / cover fixed;
}

.game-header {
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  min-height: 82px;
  padding: 10px clamp(20px, 4vw, 60px);
  border-top: 1px solid #8d6b3c;
  border-bottom: 1px solid #6e522e;
  background: rgba(3, 9, 9, 0.94);

  &__back {
    justify-self: start;
    font-size: 11px;
    letter-spacing: 0.13em;
    text-decoration: none;
    color: #a99673;
  }

  &__brand {
    display: flex;
    flex-direction: column;
    text-align: center;

    b { font-size: 26px; letter-spacing: 0.13em; color: #ddcfaf; }
    span { font-size: 11px; letter-spacing: 0.4em; color: #ba965e; }
  }

  &__room {
    justify-self: end;
    font-size: 11px;
    letter-spacing: 0.12em;

    strong { margin-left: 8px; font-size: 18px; color: $gold; }
    i {
      display: inline-block;
      width: 7px;
      height: 7px;
      margin-left: 10px;
      border-radius: 50%;
      background: #856e4c;

      &.is-online { background: #57a878; box-shadow: 0 0 8px #57a878; }
      &.is-offline { background: #a34b40; }
    }
  }
}

.game-error {
  width: min(760px, calc(100% - 32px));
  margin: 16px auto 0;
  padding: 10px 16px;
  text-align: center;
  color: #efc0b4;
  border: 1px solid rgba(167, 76, 61, 0.7);
  background: rgba(77, 24, 22, 0.72);

  button { margin-left: 12px; color: $gold; background: none; border: 0; cursor: pointer; }
}

.eyebrow {
  margin: 0 0 12px;
  font-size: 11px;
  letter-spacing: 0.34em;
  color: #c19b61;
}

.gate {
  width: min(980px, calc(100% - 40px));
  margin: 0 auto;
  padding: clamp(60px, 8vw, 108px) 0;
  text-align: center;

  h1 {
    margin: 0;
    font-size: clamp(38px, 6vw, 72px);
    line-height: 0.98;
    color: #ded0ae;
    text-shadow: 0 3px 0 #2c2016, 0 0 20px #000;

    em { font-style: normal; color: #8652a1; }
  }

  &__copy { max-width: 560px; margin: 24px auto 50px; line-height: 1.7; }
  &__choices { display: grid; grid-template-columns: 1fr 60px 1fr; align-items: center; }
  &__or { font-size: 11px; color: #806c4e; }
}

.gate-card {
  position: relative;
  min-height: 360px;
  padding: 44px 44px 36px;
  text-align: left;
  border: 1px solid #7f6035;
  background: linear-gradient(145deg, rgba(33, 31, 25, 0.96), rgba(9, 17, 16, 0.96));
  box-shadow: inset 0 0 0 4px #111713, inset 0 0 0 5px rgba(157, 116, 62, 0.32), 0 20px 45px #000;

  &__number { position: absolute; top: 20px; right: 24px; font-size: 32px; color: rgba(178, 138, 76, 0.28); }
  h2 { margin: 0 0 14px; letter-spacing: 0.11em; color: $gold; }
  p { min-height: 52px; line-height: 1.5; }
  label { display: block; margin: 26px 0; font-size: 10px; letter-spacing: 0.18em; color: #c29d65; }
  input, select {
    display: block;
    width: 100%;
    height: 48px;
    margin-top: 8px;
    padding: 0 14px;
    font: inherit;
    font-size: 18px;
    letter-spacing: 0.2em;
    color: #241e16;
    background: #dfd2b9;
    border: 2px solid #8a6b3c;
  }
}

.table-room { width: min(1240px, calc(100% - 36px)); margin: 0 auto; }
.table-room__heading {
  position: relative;
  padding: 40px 0 18px;
  text-align: center;

  h1 { margin: 0; font-size: clamp(28px, 4vw, 48px); letter-spacing: 0.1em; color: #ddcfad; }
  .text-button { position: absolute; right: 0; bottom: 24px; }
}

.text-button { padding: 0; font: inherit; font-size: 10px; letter-spacing: 0.16em; color: #9f8b69; background: none; border: 0; cursor: pointer; }

.scoreboard {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 34px;
  margin-bottom: 22px;

  div { display: grid; grid-template-columns: auto auto; gap: 0 12px; align-items: center; }
  span { font-size: 10px; letter-spacing: 0.18em; }
  b { grid-row: span 2; font-size: 32px; color: $gold; }
  small { font-size: 9px; letter-spacing: 4px; color: #59482f; }
  i { width: 1px; height: 38px; background: #70562f; }
}

.players { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 10px; margin-bottom: 16px; }
.player {
  position: relative;
  min-height: 100px;
  padding: 14px;
  border: 1px solid rgba(128, 94, 48, 0.7);
  background: rgba(8, 15, 14, 0.86);

  &--me { border-color: #a68147; box-shadow: inset 0 0 18px rgba(114, 68, 137, 0.2); }
  &--confirmed { border-bottom: 2px solid #6da184; }
  &--empty { display: grid; place-items: center; font-size: 9px; letter-spacing: 0.2em; color: #5f5544; border-style: dashed; }
  &__identity { display: flex; gap: 9px; align-items: center; }
  &__identity > i { width: 16px; height: 16px; border: 1px solid #b08b50; border-radius: 50%; }
  &__identity div { display: flex; flex-direction: column; min-width: 0; }
  &__identity b { overflow: hidden; font-size: 13px; color: #d9caab; text-overflow: ellipsis; white-space: nowrap; }
  &__identity span { margin-top: 3px; font-size: 8px; letter-spacing: 0.2em; color: #8b795e; }
  &__cards { display: flex; justify-content: center; gap: 5px; margin-top: 12px; }
  &__state, &__seal { display: block; margin-top: 18px; font-size: 9px; letter-spacing: 0.17em; color: #806e54; }
  &__state.is-ready, &__seal { color: #73a486; }
  &__chip { position: absolute; top: 10px; right: 10px; display: grid; place-items: center; width: 27px; height: 27px; color: #f0ddb8; border: 2px dashed #c29a5b; border-radius: 50%; background: #563876; }
  &__remove {
    position: absolute;
    top: 8px;
    right: 10px;
    padding: 0 4px;
    font: inherit;
    font-size: 20px;
    line-height: 1;
    color: #88765d;
    background: none;
    border: 0;
    cursor: pointer;

    &:hover { color: #d39a88; }
  }
  &__hand { margin: 9px 0 0; font-size: 9px; text-align: center; letter-spacing: 0.1em; color: $gold; }
}

.game-table {
  padding: clamp(18px, 3vw, 34px);
  border: 2px solid #76572f;
  border-radius: 48%;
  background: linear-gradient(145deg, #24170f, #0e0b08);
  box-shadow: 0 24px 50px #000;

  &__felt {
    padding: 26px;
    text-align: center;
    border: 1px solid rgba(180, 136, 74, 0.48);
    border-radius: 48%;
    background: radial-gradient(ellipse, #183c35 0%, #0b211f 58%, #071311 100%);
  }
  &__felt > p:first-child { margin: 0 0 16px; font-size: 9px; letter-spacing: 0.28em; color: #9f875f; }
  &__instruction { margin: 18px 0 0; font-size: 11px; font-style: italic; color: #9c9077; }
  &__result { margin: 18px 0 0; letter-spacing: 0.12em; color: $gold; }
}

.community-cards { display: flex; justify-content: center; gap: clamp(5px, 1vw, 12px); }
.card-slot { display: grid; place-items: center; width: clamp(64px, 7vw, 92px); aspect-ratio: 0.6; color: #31564c; border: 1px dashed rgba(166, 131, 77, 0.4); border-radius: 4px; background: rgba(0, 0, 0, 0.16); }

.actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: center;
  gap: 22px;
  padding: 34px 10px 0;
  text-align: center;

  p { flex-basis: 100%; margin: 0; font-size: 12px; letter-spacing: 0.08em; }
  strong { color: $gold; }
}

.chips { display: flex; gap: 10px; }
.chips button {
  width: 48px;
  height: 48px;
  font: inherit;
  font-weight: 700;
  color: #d9c5a1;
  border: 2px dashed #ae8950;
  border-radius: 50%;
  background: #2a1d31;
  cursor: pointer;

  &.is-selected { color: #fff2cd; background: #69428d; box-shadow: 0 0 18px rgba(126, 75, 158, 0.8); }
  &:disabled { opacity: 0.25; cursor: not-allowed; }
}

@media (max-width: 700px) {
  .game-header { grid-template-columns: 1fr 1fr; }
  .game-header__brand { display: none; }
  .gate { padding-top: 52px; }
  .gate__choices { grid-template-columns: 1fr; gap: 18px; }
  .gate__or { display: none; }
  .gate-card { min-height: auto; padding: 34px 30px 28px; }
  .table-room__heading .text-button { position: static; margin-top: 15px; }
  .players { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .game-table { padding: 9px; border-radius: 28px; }
  .game-table__felt { padding: 18px 8px; border-radius: 22px; }
  .community-cards { overflow-x: auto; justify-content: flex-start; padding: 0 8px 12px; }
  .community-cards :deep(.playing-card), .card-slot { flex: 0 0 62px; }
}
</style>
