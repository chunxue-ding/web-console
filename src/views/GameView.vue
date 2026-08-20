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
import threePlayerComplete from '@/assets/game-source/three-player-complete.png'
import threePlayerTable from '@/assets/game-source/three-player-table.png'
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
const maxPlayers = 3
const busy = ref(false)
const error = ref('')
const socketStatus = ref<'idle' | 'connecting' | 'online' | 'offline'>('idle')
let socket: WebSocket | null = null
let leaving = false

const currentPlayer = computed(() => room.value?.players.find((player) => player.id === auth.user?.id))
const isHost = computed(() => room.value?.host_id === auth.user?.id)
const allReady = computed(() => Boolean(room.value && room.value.players.length === 3 && room.value.players.every((player) => player.ready)))
const claimedRanks = computed(() => new Set(room.value?.players.filter((player) => player.id !== auth.user?.id).map((player) => player.chip).filter(Boolean)))
const tableSeats = computed<Array<GamePlayer | null>>(() => {
  const players = room.value?.players ?? []
  const me = players.find((player) => player.id === auth.user?.id) ?? players.at(-1) ?? null
  const others = players.filter((player) => player.id !== me?.id)
  return [others[0] ?? null, others[1] ?? null, me]
})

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
  if (nextRoom.max_players !== 3) throw new Error('当前版本仅支持三人房间')
  setRoom(nextRoom)
  await router.replace({ name: 'game', query: { room: nextRoom.code } })
  connectSocket(nextRoom.code)
}

async function onCreate(): Promise<void> {
  busy.value = true
  error.value = ''
  try {
    await enterRoom(await createRoom(maxPlayers))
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
  <main class="game-page" :class="{ 'game-page--table': room }">
    <header v-if="!room" class="game-header">
      <RouterLink class="game-header__back" to="/home">← RETURN TO R'LYEH</RouterLink>
      <div class="game-header__brand"><b>CTHULHU</b><span>POKER</span></div>
      <span aria-hidden="true" />
    </header>

    <p v-if="error" class="game-error" role="alert">
      {{ error }}
      <button v-if="room && socketStatus === 'offline'" type="button" @click="connectSocket(room.code)">RECONNECT</button>
    </p>

    <section v-if="!room" class="gate">
      <p class="eyebrow">THE TABLE AWAITS</p>
      <h1>ENTER THE<br /><em>FORBIDDEN GAME</em></h1>
      <p class="gate__copy">Gather exactly three players. Claim your rank, trust your hand, and keep the alarm silent.</p>

      <div class="gate__choices">
        <article class="gate-card">
          <span class="gate-card__number">I</span>
          <h2>CREATE A ROOM</h2>
          <p>Open a private table and invite your fellow investigators.</p>
          <div class="gate-card__players"><span>PLAYERS</span><b>3</b><small>THREE-PLAYER TABLE</small></div>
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

    <section v-else class="table-room" aria-label="Three-player poker table">
      <img class="table-room__art" :src="threePlayerTable" alt="" />

      <div class="table-room__utility">
        <RouterLink to="/home">← HOME</RouterLink>
        <span>ROOM <strong>{{ room.code }}</strong><i :class="`is-${socketStatus}`" /></span>
        <button type="button" @click="leaveTable">LEAVE</button>
      </div>

      <div class="alarm-track" aria-label="Alarm progress">
        <span>警报进度</span>
        <div class="alarm-track__nodes">
          <i
            v-for="index in 7"
            :key="index"
            :class="{ 'is-lit': index <= room.alarms, 'is-current': index === room.alarms + 1 }"
          >{{ index === room.alarms + 1 ? room.alarms : '' }}</i>
        </div>
      </div>

      <div class="vault-panel">
        <img :src="threePlayerComplete" alt="" />
        <div><b>{{ room.vaults }}</b><small>/ 3 VAULTS</small></div>
        <div><b>{{ room.pot }}</b><small>POT</small></div>
      </div>

      <div class="table-status">
        <small>{{ room.status === 'lobby' ? `${room.players.length} / 3 PLAYERS` : `ROUND ${room.version}` }}</small>
        <strong>{{ statusTitle }}</strong>
      </div>

      <article
        v-for="(player, seatIndex) in tableSeats"
        :key="player?.id ?? `empty-${seatIndex}`"
        class="table-seat"
        :class="[`table-seat--${seatIndex + 1}`, { 'is-me': player?.id === auth.user?.id, 'is-confirmed': player?.confirmed }]"
      >
        <template v-if="player">
          <div class="table-seat__identity">
            <i :style="{ background: player.avatar_color || '#5b3a8e' }" />
            <div>
              <b>{{ player.name }}</b>
              <span>{{ player.is_bot ? 'BOT' : player.id === room.host_id ? 'HOST' : player.id === auth.user?.id ? 'YOU' : 'PLAYER' }}</span>
            </div>
          </div>
          <div class="table-seat__coins">
            <small>COINS</small>
            <b>{{ player.is_bot ? '∞' : (player.balance ?? '—') }}</b>
          </div>
          <button
            v-if="room.status === 'lobby' && isHost && player.is_bot"
            type="button"
            class="table-seat__remove"
            title="Remove bot"
            @click="sendCommand('remove_bot', { player_id: player.id })"
          >×</button>
          <div v-if="room.status !== 'lobby'" class="table-seat__cards">
            <template v-if="seatIndex === 2 || (room.status !== 'playing' && playerCards(player).length)">
              <PlayingCard v-for="(card, cardIndex) in playerCards(player)" :key="cardIndex" :card="card" compact />
            </template>
            <template v-else>
              <PlayingCard v-for="cardIndex in 2" :key="cardIndex" hidden compact />
            </template>
          </div>
          <p v-if="player.best_hand" class="table-seat__hand">{{ handNames[player.best_hand.category] }}</p>
          <span v-if="room.status === 'lobby'" class="table-seat__state" :class="{ 'is-ready': player.ready }">{{ player.ready ? 'READY' : 'WAITING' }}</span>
          <span v-else-if="player.chip" class="table-seat__chip">{{ player.chip }}</span>
        </template>
        <span v-else class="table-seat__empty">EMPTY SEAT</span>
      </article>

      <div v-if="room.status !== 'lobby'" class="community-zone">
        <span>公共牌区域</span>
        <div class="community-cards">
          <PlayingCard v-for="(card, index) in room.community_cards" :key="`${card.rank}-${card.suit}`" :card="card" />
          <div v-for="slot in 5 - (room.community_cards?.length ?? 0)" :key="`slot-${slot}`" class="card-slot">✦</div>
        </div>
      </div>

      <div class="table-actions">
        <template v-if="room.status === 'lobby'">
          <p>分享房间码 <strong>{{ room.code }}</strong>，三名玩家准备后即可开始。</p>
          <GothicButton
            variant="outline"
            @click="sendCommand('set_ready', { ready: !currentPlayer?.ready })"
          >
            {{ currentPlayer?.ready ? 'CANCEL READY' : 'I AM READY' }}
          </GothicButton>
          <GothicButton v-if="isHost && room.players.length < 3" variant="outline" @click="sendCommand('add_bot')">ADD BOT</GothicButton>
          <GothicButton v-if="isHost" :disabled="!allReady" @click="sendCommand('start_game')">BEGIN THE RITUAL</GothicButton>
        </template>

        <template v-else-if="room.status === 'playing'">
          <p>排名预测区</p>
          <div class="chips">
            <button v-for="rank in 3" :key="rank" type="button" :class="{ 'is-selected': currentPlayer?.chip === rank }" :disabled="claimedRanks.has(rank)" @click="sendCommand('claim_chip', { rank })">{{ rank }}</button>
          </div>
          <GothicButton :disabled="!currentPlayer?.chip || currentPlayer.confirmed" @click="sendCommand('confirm_phase')">
            {{ currentPlayer?.confirmed ? '等待其他玩家' : '提交预测' }}
          </GothicButton>
        </template>

        <template v-else-if="room.status === 'round_complete'">
          <p>{{ room.round_succeeded ? 'The hands rose in perfect order.' : 'The order of hands was broken.' }}</p>
          <GothicButton v-if="isHost" @click="sendCommand('next_round')">DEAL THE NEXT ROUND</GothicButton>
          <p v-else>Waiting for the host to deal again…</p>
        </template>

        <template v-else>
          <p>{{ room.winner === 'gang' ? 'Three vaults opened. The gang has won.' : 'Three alarms sounded. The city has won.' }}</p>
          <p v-if="room.winner === 'gang' && room.payout" class="table-actions__payout">
            TREASURE {{ room.payout.total }} · EACH {{ room.payout.each }}
          </p>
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
  &__players {
    display: grid;
    grid-template-columns: 1fr auto;
    align-items: center;
    min-height: 74px;
    margin: 26px 0;
    padding: 10px 14px;
    border: 2px solid #8a6b3c;
    background: #dfd2b9;

    span, small { font-size: 10px; letter-spacing: 0.18em; color: #5b4931; }
    b { grid-row: span 2; font-size: 34px; color: #241e16; }
    small { opacity: 0.7; }
  }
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

.game-page--table {
  display: flex;
  align-items: flex-start;
  justify-content: center;
  min-height: 100svh;
  padding: 0;
  overflow: auto;
  background: #020807;

  > .game-error {
    position: fixed;
    top: 12px;
    left: 50%;
    z-index: 30;
    margin: 0;
    transform: translateX(-50%);
  }
}

.table-room {
  position: relative;
  flex: 0 0 auto;
  width: min(100vw, 177.68svh);
  aspect-ratio: 1672 / 941;
  overflow: hidden;
  color: #d6c29d;

  &__art {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: fill;
    pointer-events: none;
  }

  &__utility {
    position: absolute;
    top: 2.1%;
    right: 2.4%;
    z-index: 12;
    display: flex;
    align-items: center;
    gap: clamp(7px, 1.1vw, 18px);
    font-size: clamp(7px, 0.65vw, 11px);
    letter-spacing: 0.12em;

    a, button { color: #a99470; text-decoration: none; }
    button { padding: 0; font: inherit; background: none; border: 0; cursor: pointer; }
    strong { margin-left: 5px; color: $gold; }
    i { display: inline-block; width: 6px; height: 6px; margin-left: 6px; border-radius: 50%; background: #7c6547; }
    i.is-online { background: #61a67c; box-shadow: 0 0 7px #61a67c; }
    i.is-offline { background: #ad5147; }
  }
}

.alarm-track {
  position: absolute;
  top: 6.3%;
  left: 31.4%;
  width: 37.2%;
  padding: 1.1% 2.4% 1.4%;
  text-align: center;
  border: 1px solid rgba(145, 105, 55, 0.75);
  background: rgba(2, 15, 15, 0.9);
  box-shadow: inset 0 0 18px #000, 0 6px 16px rgba(0, 0, 0, 0.46);

  > span { display: block; margin-bottom: 1.2%; font-size: clamp(8px, 0.86vw, 15px); letter-spacing: 0.2em; color: #caa878; }

  &__nodes { display: flex; align-items: center; justify-content: space-between; }
  &__nodes i {
    position: relative;
    display: grid;
    place-items: center;
    width: clamp(15px, 2.25vw, 38px);
    aspect-ratio: 1;
    font: inherit;
    font-size: clamp(7px, 0.85vw, 14px);
    color: #ead9ba;
    border: 2px solid #65543b;
    border-radius: 50%;
    background: #080b0b;
  }
  &__nodes i:not(:last-child)::after { position: absolute; top: 50%; left: 100%; width: clamp(12px, 2.5vw, 42px); height: 1px; content: ''; background: #725b38; }
  &__nodes i.is-lit { background: radial-gradient(circle, #f2c35f, #8b5418 55%, #1a1109); box-shadow: 0 0 12px #d79a32; }
  &__nodes i.is-current { border-color: #b47ade; background: radial-gradient(circle, #7e51ab, #291634); box-shadow: 0 0 14px #8e4fbc; }
}

.vault-panel {
  position: absolute;
  top: 14.1%;
  left: 2.2%;
  width: 16.3%;
  height: 23.5%;
  overflow: hidden;

  > img {
    position: absolute;
    top: -60%;
    left: -13.5%;
    width: 613.5%;
    height: 425.5%;
    max-width: none;
    pointer-events: none;
  }

  > div {
    position: absolute;
    right: 8%;
    bottom: 0;
    left: 8%;
    display: flex;
    align-items: baseline;
    justify-content: center;
    gap: 7%;
    min-height: 31%;
    padding-top: 3%;
    color: #dfc084;
    background: #021110;
  }

  b { font-size: clamp(18px, 2.5vw, 42px); font-weight: 400; text-shadow: 0 0 16px rgba(170, 116, 42, 0.5); }
  small { font-size: clamp(6px, 0.55vw, 9px); letter-spacing: 0.12em; color: #99815c; }
}

.table-status {
  position: absolute;
  top: 18.8%;
  left: 50%;
  z-index: 3;
  display: flex;
  flex-direction: column;
  gap: 4px;
  text-align: center;
  transform: translateX(-50%);

  small { font-size: clamp(6px, 0.52vw, 9px); letter-spacing: 0.2em; color: #9d865f; }
  strong { font-size: clamp(10px, 1vw, 17px); letter-spacing: 0.13em; color: #d2b98e; }
}

.table-seat {
  position: absolute;
  z-index: 5;
  width: 17.5%;
  min-height: 11%;
  padding: 0.7%;
  border: 1px solid rgba(134, 98, 50, 0.72);
  background: linear-gradient(90deg, rgba(3, 15, 15, 0.96), rgba(8, 23, 21, 0.88));
  box-shadow: 0 8px 18px rgba(0, 0, 0, 0.48);

  &--1 { top: 29%; left: 20.2%; }
  &--2 { top: 29%; right: 2.3%; }
  &--3 { bottom: 7%; left: 24%; }
  &.is-me { border-color: #96704a; box-shadow: inset 0 0 20px rgba(109, 64, 138, 0.25), 0 8px 18px rgba(0, 0, 0, 0.48); }
  &.is-confirmed { border-bottom-color: #7dba91; }

  &__identity { display: flex; align-items: center; gap: 6%; }
  &__identity > i { flex: 0 0 auto; width: clamp(19px, 2.9vw, 49px); aspect-ratio: 1; border: 2px solid #9d7843; border-radius: 50%; box-shadow: 0 0 10px rgba(0, 0, 0, 0.8); }
  &__identity div { display: flex; flex-direction: column; min-width: 0; }
  &__identity b { overflow: hidden; font-size: clamp(8px, 0.92vw, 15px); color: #dac69f; text-overflow: ellipsis; white-space: nowrap; }
  &__identity span, &__state { margin-top: 4px; font-size: clamp(5px, 0.46vw, 8px); letter-spacing: 0.19em; color: #8f7a58; }
  &__state { display: block; text-align: right; }
  &__state.is-ready { color: #77ae8b; }
  &__coins {
    display: flex;
    align-items: baseline;
    gap: 6px;
    margin-top: 6px;
    font-family: inherit;

    small { font-size: 10px; letter-spacing: 0.18em; opacity: 0.55; }
    b { font-size: 15px; color: #e8c56a; }
  }
  &__cards { position: absolute; top: 108%; left: 50%; display: flex; gap: 4%; transform: translateX(-50%); }
  &__cards :deep(.playing-card) { width: clamp(29px, 3.4vw, 58px); }
  &--3 .table-seat__cards { top: auto; right: -96%; bottom: 0; left: auto; transform: none; }
  &--3 .table-seat__cards :deep(.playing-card) { width: clamp(42px, 5.5vw, 92px); }
  &__hand { margin: 5px 0 0; font-size: clamp(5px, 0.5vw, 9px); text-align: right; color: $gold; }
  &__chip { position: absolute; top: 50%; right: -14%; display: grid; place-items: center; width: clamp(18px, 2.2vw, 36px); aspect-ratio: 1; color: #f4dfb7; border: 2px solid #b89055; border-radius: 50%; background: #5a3479; transform: translateY(-50%); }
  &__remove { position: absolute; top: 3px; right: 5px; padding: 0 4px; font: inherit; color: #a18a65; background: none; border: 0; cursor: pointer; }
  &__empty { display: grid; min-height: clamp(30px, 4vw, 64px); place-items: center; font-size: clamp(6px, 0.55vw, 9px); letter-spacing: 0.18em; color: #655a48; }
}

.community-zone {
  position: absolute;
  top: 22.2%;
  left: 39.2%;
  width: 27.8%;
  text-align: center;

  > span { display: block; margin-bottom: 2.4%; font-size: clamp(8px, 1vw, 17px); letter-spacing: 0.2em; color: #caa775; }
}

.community-cards { display: flex; justify-content: center; gap: 2.2%; }
.community-cards :deep(.playing-card) { width: clamp(35px, 4.9vw, 82px); }
.card-slot { display: grid; width: clamp(35px, 4.9vw, 82px); aspect-ratio: 0.6; place-items: center; color: #31564c; border: 1px solid rgba(135, 99, 53, 0.64); border-radius: 4px; background: rgba(1, 8, 8, 0.42); }

.table-actions {
  position: absolute;
  right: 4.2%;
  bottom: 7%;
  z-index: 8;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: center;
  width: 27%;
  gap: clamp(5px, 0.8vw, 13px);
  padding: 1.2%;
  text-align: center;
  border: 1px solid rgba(132, 96, 50, 0.75);
  background: rgba(3, 13, 13, 0.9);
  box-shadow: inset 0 0 16px #000;

  p { flex-basis: 100%; margin: 0; font-size: clamp(7px, 0.72vw, 12px); letter-spacing: 0.12em; color: #c3a875; }
  strong { color: $gold; }
  :deep(.gothic-button) { min-height: clamp(26px, 3vw, 46px); padding: 0 clamp(8px, 1.1vw, 18px); font-size: clamp(6px, 0.55vw, 9px); }
}

.table-actions p.table-actions__payout {
  margin: 4px 0 0;
  font-size: 13px;
  letter-spacing: 0.14em;
  color: #e8c56a;
}

.chips { display: flex; gap: 10px; }
.chips button {
  width: clamp(25px, 3vw, 48px);
  height: clamp(25px, 3vw, 48px);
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
  .table-room__utility { top: 1.5%; }
  .table-seat { padding: 0.45%; }
  .table-actions { bottom: 5%; }
}
</style>
