# 登录前端（web-console）实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为 `/Users/dn/user` 的 Go 登录后端构建 Vue 3 前端：登录页（密码+邀请码双区块）、注册页、用户信息页，UI 哥特风近似还原参考图。

**Architecture:** 分层组件化——`components/gothic/`（纯 UI 组件）、`components/auth/`（业务表单）、`views/`（页面）、`api/`（axios 封装+拦截器）、`stores/`（Pinia 会话状态）。Vite dev 代理 `/api → :8888` 规避 CORS。

**Tech Stack:** Vue 3.5 + TypeScript + Vite 6 + Pinia + Vue Router 4 + axios + 自定义 SCSS（无组件库、无外部字体）。

**Spec:** `docs/superpowers/specs/2026-08-19-login-frontend-design.md`

> **2026-08-19 范围修订**（用户确认）：登录后页面从"极简用户信息页"升级为按 `homepage.png` 的完整主页。路由 `/me` 改为 `/home`；Task 5 增加 Step 0 做路由迁移；Task 5/6 登录成功跳转目标改为 `/home`；Task 7 重写为主页（HomeHeader/HeroSection/FeatureCards/SiteFooter + HomeView + README）。Task 3/4 已按旧计划交付 `/me`，属预期历史，由 Task 5 Step 0 迁移。

## Global Constraints

- 端口：前端 dev :5173，后端 :8888；Vite 代理 `'/api' → http://localhost:8888`
- 认证：JWT 放 `Authorization: Bearer <token>`；localStorage 键 `wc_token` / `wc_user`（常量定义在 `src/constants.ts`）
- 后端错误约定：业务错误 HTTP 200 + `{code!=0, message}`；HTTP 401 = 未认证 → 清会话跳 `/login`
- 错误码中文映射（`api/http.ts`）：100001 输入格式有误，请检查 / 100002 邀请码无效 / 100003 该邮箱已注册 / 100004 邮箱或密码错误 / 100005 该账号未设置密码，请用邀请码登录 / 100006 尝试过于频繁，请 10 分钟后再试 / 401 登录已过期，请重新登录 / 其他 服务异常，请稍后重试 / 无响应 网络异常，请稍后重试
- 前端校验规则同后端：邮箱 `^[^@\s]+@[^@\s]+\.[^@\s]+$`；注册密码 ≥8 位；邀请码非空
- 文案：界面英文（对照参考图），错误/提示中文
- 不写单测（spec §1 范围外）。每个任务的验证 = `npm run build`（含 vue-tsc 类型检查）通过 + 浏览器手工走查
- 后端联调需启动：`cd /Users/dn/user && make up && make run`（首次需 `cp etc/user-api.example.yaml etc/user-api.yaml`）；有效邀请码查 `etc/user-api.yaml` 的 `InviteCodes`
- 网络受限：`npm install` 失败/超时则重试 `npm install --registry=https://registry.npmmirror.com`
- 提交信息用 Conventional Commits（全局 commit-msg hook 强制校验），如 `feat: ...`、`chore: ...`
- 参考图 `jimeng-*.png` 不入库（.gitignore 忽略），设计还原以 spec §5 调色板为准

---

### Task 1: 项目脚手架与构建链路

**Files:**
- Create: `package.json`, `.gitignore`, `index.html`, `vite.config.ts`, `tsconfig.json`
- Create: `src/vite-env.d.ts`, `src/main.ts`, `src/App.vue`（占位）, `src/styles/main.scss`（最小版）

**Interfaces:**
- Produces: 可运行的 Vite dev server（:5173）；`npm run build` 类型检查+构建通过；`@` → `src` 路径别名；SCSS 全局注入 `@/styles/_variables` 与 `@/styles/_mixins`（后续任务依赖）

- [ ] **Step 1: 写 `package.json`**

```json
{
  "name": "web-console",
  "private": true,
  "version": "0.1.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vue-tsc --noEmit && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "axios": "^1.7.9",
    "pinia": "^2.3.1",
    "vue": "^3.5.13",
    "vue-router": "^4.5.0"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "^5.2.1",
    "sass": "^1.83.0",
    "typescript": "~5.7.3",
    "vite": "^6.0.5",
    "vue-tsc": "^2.2.0"
  }
}
```

- [ ] **Step 2: 写 `.gitignore`**

```
node_modules/
dist/
.DS_Store
*.local
jimeng-*.png
```

- [ ] **Step 3: 写 `index.html`**

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" href="data:," />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>CTHULHU POKER</title>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
```

- [ ] **Step 4: 写 `vite.config.ts`**

```ts
import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) },
  },
  css: {
    preprocessorOptions: {
      // 每个样式块自动可用 $变量 与 mixin（_variables/_mixins 自身不会被注入，
      // 因为 sass 编译器从 @use 内部加载它们，不经过 vite 预处理）
      scss: {
        additionalData: `@use "@/styles/_variables" as *;\n@use "@/styles/_mixins" as *;\n`,
      },
    },
  },
  server: {
    port: 5173,
    proxy: { '/api': 'http://localhost:8888' },
  },
})
```

- [ ] **Step 5: 写 `tsconfig.json`**

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "jsx": "preserve",
    "sourceMap": true,
    "resolveJsonModule": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "noEmit": true,
    "lib": ["ES2022", "DOM", "DOM.Iterable"],
    "types": ["vite/client"],
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["src/**/*.ts", "src/**/*.vue"]
}
```

- [ ] **Step 6: 写 `src/vite-env.d.ts`**

```ts
/// <reference types="vite/client" />
```

- [ ] **Step 7: 写 `src/main.ts`**

```ts
import { createApp } from 'vue'

import App from './App.vue'
import './styles/main.scss'

createApp(App).mount('#app')
```

- [ ] **Step 8: 写 `src/App.vue`（占位，Task 3 换成 RouterView）**

```vue
<template>
  <div class="app-root">web-console</div>
</template>
```

- [ ] **Step 9: 写 `src/styles/main.scss`（最小版；不要写 `@use`，additionalData 已注入）**

```scss
* {
  box-sizing: border-box;
}

body {
  margin: 0;
  min-height: 100vh;
  background: #1a1612;
  color: #b9ab8f;
  font-family: 'Cinzel', 'Playfair Display', 'Times New Roman', serif;
}
```

注意：Task 2 建立 `_variables.scss`/`_mixins.scss` 后 additionalData 才生效，本步先用字面量颜色（无需变量文件也能编译——additionalData 引用的两个文件此时必须存在）。**因此本任务先创建空占位文件** `src/styles/_variables.scss` 与 `src/styles/_mixins.scss`（内容各为空注释 `// 占位，Task 2 填充`）。

- [ ] **Step 10: 安装依赖**

Run: `npm install`（失败/超时则 `npm install --registry=https://registry.npmmirror.com`）
Expected: 生成 `node_modules/` 与 `package-lock.json`，退出码 0

- [ ] **Step 11: 验证构建**

Run: `npm run build`
Expected: vue-tsc 无错误，vite 产出 `dist/`，退出码 0

- [ ] **Step 12: 验证 dev server**

Run: `npm run dev`（后台起，稍后停掉）
浏览器打开 `http://localhost:5173`
Expected: 暗色背景页面显示 "web-console"

- [ ] **Step 13: Commit**

```bash
git add -A && git commit -m "chore: Vite+Vue3+TS 脚手架（代理 /api→8888，SCSS 全局注入）"
```

---

### Task 2: 哥特风样式系统与 Gothic UI 组件

**Files:**
- Modify: `src/styles/_variables.scss`（填充调色板）
- Modify: `src/styles/_mixins.scss`（填充 mixin）
- Modify: `src/styles/main.scss`（升级为暗色径向背景）
- Create: `src/components/gothic/GothicCard.vue`, `src/components/gothic/GothicInput.vue`, `src/components/gothic/GothicButton.vue`
- Modify: `src/App.vue`（临时演示三个组件；Task 3 覆盖）

**Interfaces:**
- Produces（后续任务按此使用）:
  - `<GothicCard>` 默认插槽，金渐变边框+四角饰线，宽 100%，外层自定宽
  - `<GothicInput v-model="str" label="Password" type="password" placeholder="..." :error="str" />`，props 全可选：`label?/placeholder?/type?: 'text'|'password'/error?`
  - `<GothicButton variant="solid|outline" :loading :disabled block>SIGN IN</GothicButton>`，props 全可选，默认 `variant="solid"`
  - SCSS 变量：`$gold #d4af37`、`$gold-bright #ffd700`、`$gold-dim #9a7b2d`、`$page-bg #1a1612`、`$card-bg #2a241d`、`$card-bg-deep #211c16`、`$input-bg #e8dcc8`、`$input-text #2a241d`、`$purple #5b3a8e`、`$purple-deep #3f2866`、`$error #c0392b`、`$text-muted #b9ab8f`、`$cream #f2e8cf`、`$font-serif`
  - Mixin：`gold-glow($blur, $alpha)`（金色发光）、`focus-gold()`（focus-within 金边+光晕）——组件样式块直接 `@include`，变量直接 `$gold` 引用（additionalData 注入）

- [ ] **Step 1: 填充 `src/styles/_variables.scss`**

```scss
// 调色板 —— 对照参考图（spec §5）
$gold: #d4af37;          // 主金色：标题/边框
$gold-bright: #ffd700;   // hover 高亮
$gold-dim: #9a7b2d;      // 暗金：次要边框
$page-bg: #1a1612;       // 页面背景
$card-bg: #2a241d;       // 卡片底
$card-bg-deep: #211c16;  // 卡片底(深)
$input-bg: #e8dcc8;      // 输入框米色
$input-text: #2a241d;    // 输入文字
$purple: #5b3a8e;        // 按钮紫
$purple-deep: #3f2866;   // 按钮紫(深)
$error: #c0392b;         // 错误提示
$text-muted: #b9ab8f;    // 次要文字
$cream: #f2e8cf;         // 按钮文字
$font-serif: 'Cinzel', 'Playfair Display', 'Times New Roman', serif;
```

- [ ] **Step 2: 填充 `src/styles/_mixins.scss`**

```scss
// 内部用命名空间 v. 引用变量，避免与组件侧 as * 注入冲突
@use './variables' as v;

@mixin gold-glow($blur: 6px, $alpha: 0.35) {
  text-shadow: 0 0 $blur rgba(212, 175, 55, $alpha);
}

@mixin focus-gold {
  &:focus-within {
    border-color: v.$gold;
    box-shadow: 0 0 6px rgba(212, 175, 55, 0.35);
  }
}
```

- [ ] **Step 3: 升级 `src/styles/main.scss`（不要写 @use，已注入）**

```scss
* {
  box-sizing: border-box;
}

body {
  margin: 0;
  min-height: 100vh;
  font-family: $font-serif;
  color: $text-muted;
  background: radial-gradient(80% 60% at 50% 30%, #2b241c 0%, $page-bg 70%) $page-bg;
}

a {
  color: $gold;
}
```

- [ ] **Step 4: 写 `src/components/gothic/GothicCard.vue`**

```vue
<template>
  <div class="gothic-card">
    <div class="gothic-card__inner">
      <i class="gothic-card__corners" aria-hidden="true" />
      <slot />
    </div>
  </div>
</template>

<style lang="scss" scoped>
.gothic-card {
  box-sizing: border-box;
  padding: 3px;
  border-radius: 14px;
  background: linear-gradient(150deg, $gold-dim 0%, $gold 45%, $gold-dim 100%);
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.6);

  &__inner {
    position: relative;
    border-radius: 11px;
    background: radial-gradient(120% 100% at 50% 0%, $card-bg 0%, $card-bg-deep 100%);
    padding: 36px 40px;
  }

  // 四角金色饰线（近似参考图的华丽边角）
  &__corners {
    position: absolute;
    inset: 10px;
    pointer-events: none;
    background:
      linear-gradient($gold, $gold) left top / 18px 2px no-repeat,
      linear-gradient($gold, $gold) left top / 2px 18px no-repeat,
      linear-gradient($gold, $gold) right top / 18px 2px no-repeat,
      linear-gradient($gold, $gold) right top / 2px 18px no-repeat,
      linear-gradient($gold, $gold) left bottom / 18px 2px no-repeat,
      linear-gradient($gold, $gold) left bottom / 2px 18px no-repeat,
      linear-gradient($gold, $gold) right bottom / 18px 2px no-repeat,
      linear-gradient($gold, $gold) right bottom / 2px 18px no-repeat;
  }
}
</style>
```

- [ ] **Step 5: 写 `src/components/gothic/GothicInput.vue`**

```vue
<script setup lang="ts">
import { ref } from 'vue'

withDefaults(
  defineProps<{
    label?: string
    placeholder?: string
    type?: 'text' | 'password'
    error?: string
  }>(),
  { label: '', placeholder: '', type: 'text', error: '' },
)

const model = defineModel<string>({ default: '' })
const showPwd = ref(false)
</script>

<template>
  <div class="gothic-input" :class="{ 'is-error': !!error }">
    <label v-if="label" class="gothic-input__label">{{ label }}</label>
    <div class="gothic-input__box">
      <input
        v-model="model"
        class="gothic-input__field"
        :type="type === 'password' ? (showPwd ? 'text' : 'password') : type"
        :placeholder="placeholder"
      />
      <button
        v-if="type === 'password'"
        type="button"
        class="gothic-input__eye"
        :aria-label="showPwd ? '隐藏密码' : '显示密码'"
        @click="showPwd = !showPwd"
      >
        <svg
          v-if="!showPwd"
          viewBox="0 0 24 24"
          width="18"
          height="18"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
          <circle cx="12" cy="12" r="3" />
        </svg>
        <svg
          v-else
          viewBox="0 0 24 24"
          width="18"
          height="18"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path
            d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"
          />
          <line x1="1" y1="1" x2="23" y2="23" />
        </svg>
      </button>
    </div>
    <p v-if="error" class="gothic-input__error">{{ error }}</p>
  </div>
</template>

<style lang="scss" scoped>
.gothic-input {
  margin-bottom: 14px;
  text-align: left;

  &__label {
    display: block;
    margin-bottom: 6px;
    font-size: 12px;
    letter-spacing: 0.18em;
    color: $gold;
  }

  &__box {
    display: flex;
    align-items: center;
    background: $input-bg;
    border: 1.5px solid $gold-dim;
    border-radius: 4px;
    @include focus-gold;
  }

  &__field {
    flex: 1;
    width: 100%;
    padding: 10px 12px;
    border: none;
    outline: none;
    background: transparent;
    color: $input-text;
    font-family: inherit;
    font-size: 14px;

    &::placeholder {
      color: rgba(42, 36, 29, 0.45);
      font-style: italic;
    }
  }

  &__eye {
    display: flex;
    padding: 0 10px;
    border: none;
    background: none;
    color: $gold-dim;
    cursor: pointer;

    &:hover {
      color: $gold;
    }
  }

  &__error {
    margin: 4px 0 0;
    font-size: 12px;
    color: $error;
  }

  // 错误态边框覆盖 focus-gold（更高优先级，写在后面）
  &.is-error .gothic-input__box,
  &.is-error .gothic-input__box:focus-within {
    border-color: $error;
    box-shadow: none;
  }
}
</style>
```

- [ ] **Step 6: 写 `src/components/gothic/GothicButton.vue`**

```vue
<script setup lang="ts">
withDefaults(
  defineProps<{
    variant?: 'solid' | 'outline'
    loading?: boolean
    disabled?: boolean
    block?: boolean
  }>(),
  { variant: 'solid', loading: false, disabled: false, block: false },
)
</script>

<template>
  <button
    type="button"
    class="gothic-button"
    :class="[`is-${variant}`, { 'is-block': block }]"
    :disabled="disabled || loading"
  >
    <span v-if="loading" class="gothic-button__spinner" aria-hidden="true" />
    <slot />
  </button>
</template>

<style lang="scss" scoped>
.gothic-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 12px 28px;
  font-family: inherit;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: $cream;
  background: linear-gradient(180deg, $purple, $purple-deep);
  border: 2px solid $gold;
  border-radius: 6px;
  cursor: pointer;
  transition: border-color 0.2s, box-shadow 0.2s;

  &:hover:not(:disabled) {
    border-color: $gold-bright;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.4);
  }

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  &.is-outline {
    background: transparent;
    color: $gold;
  }

  &.is-block {
    width: 100%;
  }

  &__spinner {
    width: 14px;
    height: 14px;
    margin-right: 8px;
    border: 2px solid rgba(242, 232, 207, 0.4);
    border-top-color: $cream;
    border-radius: 50%;
    animation: gothic-button-spin 0.8s linear infinite;
  }
}

@keyframes gothic-button-spin {
  to {
    transform: rotate(360deg);
  }
}
</style>
```

- [ ] **Step 7: 临时演示——覆盖 `src/App.vue`**

```vue
<script setup lang="ts">
import { ref } from 'vue'

import GothicButton from '@/components/gothic/GothicButton.vue'
import GothicCard from '@/components/gothic/GothicCard.vue'
import GothicInput from '@/components/gothic/GothicInput.vue'

const email = ref('')
const password = ref('')
const loading = ref(false)
</script>

<template>
  <div style="min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 24px">
    <GothicCard style="width: 100%; max-width: 420px">
      <!-- 内联 style 不能用 SCSS 变量（additionalData 只作用于样式块），颜色写死字面量 -->
      <h1 style="margin: 0 0 26px; text-align: center; color: #d4af37; letter-spacing: 0.16em">CTHULHU POKER</h1>
      <GothicInput v-model="email" label="Email" placeholder="Email or Username" />
      <GothicInput v-model="password" label="Password" type="password" placeholder="Password" error="示例错误提示" />
      <GothicButton block @click="loading = !loading">SIGN IN</GothicButton>
    </GothicCard>
  </div>
</template>
```

- [ ] **Step 8: 构建验证**

Run: `npm run build`
Expected: 类型检查+构建通过

- [ ] **Step 9: 浏览器目检**

`npm run dev` → `http://localhost:5173`
Expected:
- 金色渐变边框卡片、圆角、四角有金色 L 形饰线，深色内底
- 米色输入框，聚焦时金边+光晕；密码框右侧眼睛图标点击可切换明文
- 紫底金边按钮，hover 边框变亮；点击 SIGN IN 出现 spinner 且按钮禁用
- "示例错误提示" 暗红显示，输入框边框变红

- [ ] **Step 10: Commit**

```bash
git add -A && git commit -m "feat: 哥特风样式系统与 GothicCard/Input/Button 组件"
```

---

### Task 3: 路由、Pinia 会话 store 与守卫

**Files:**
- Create: `src/constants.ts`, `src/stores/auth.ts`, `src/router/index.ts`
- Create: `src/views/LoginView.vue`（占位）、`src/views/RegisterView.vue`（占位）、`src/views/MeView.vue`（占位）
- Modify: `src/main.ts`（挂 pinia+router）、`src/App.vue`（换 `<RouterView/>`，删除 Task 2 演示）

**Interfaces:**
- Consumes: Task 1 的别名/构建链路
- Produces（后续任务依赖）:
  - `useAuthStore()`：`token: Ref<string>`、`user: Ref<UserInfo|null>`、`isLoggedIn: ComputedRef<boolean>`、`setSession(token: string, user: UserInfo): void`、`setUser(user: UserInfo): void`、`clear(): void`
  - `router`（default export），路由 `/login`、`/register`、`/me`；meta：`requiresAuth?: boolean`、`guestOnly?: boolean`；`/` 重定向 `/login`
  - `TOKEN_KEY = 'wc_token'`、`USER_KEY = 'wc_user'`（`src/constants.ts`）
  - `UserInfo` 类型在 Task 4 的 `src/api/types.ts`——本任务 store 先用本地最小接口声明？**否**：为避免类型重复，本任务一并创建 `src/api/types.ts`（见 Step 1），Task 4 直接往 `api/` 加 http/auth

- [ ] **Step 1: 写 `src/constants.ts` 与 `src/api/types.ts`**

`src/constants.ts`：

```ts
export const TOKEN_KEY = 'wc_token'
export const USER_KEY = 'wc_user'
```

`src/api/types.ts`（对齐后端 `internal/types/types.go`）：

```ts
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
```

- [ ] **Step 2: 写 `src/stores/auth.ts`**

```ts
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
```

- [ ] **Step 3: 写三个占位 view**

`src/views/LoginView.vue`：

```vue
<template>
  <main class="login-placeholder"><h1>Login</h1></main>
</template>
```

`src/views/RegisterView.vue`：

```vue
<template>
  <main class="register-placeholder"><h1>Register</h1></main>
</template>
```

`src/views/MeView.vue`：

```vue
<template>
  <main class="me-placeholder"><h1>Me</h1></main>
</template>
```

- [ ] **Step 4: 写 `src/router/index.ts`**

```ts
import { createRouter, createWebHistory } from 'vue-router'

import { useAuthStore } from '@/stores/auth'

declare module 'vue-router' {
  interface RouteMeta {
    requiresAuth?: boolean
    guestOnly?: boolean
  }
}

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', redirect: '/login' },
    {
      path: '/login',
      name: 'login',
      component: () => import('@/views/LoginView.vue'),
      meta: { guestOnly: true },
    },
    {
      path: '/register',
      name: 'register',
      component: () => import('@/views/RegisterView.vue'),
      meta: { guestOnly: true },
    },
    {
      path: '/me',
      name: 'me',
      component: () => import('@/views/MeView.vue'),
      meta: { requiresAuth: true },
    },
  ],
})

router.beforeEach((to) => {
  const auth = useAuthStore()
  if (to.meta.requiresAuth && !auth.isLoggedIn) return { name: 'login' }
  if (to.meta.guestOnly && auth.isLoggedIn) return { name: 'me' }
})

export default router
```

- [ ] **Step 5: 更新 `src/main.ts`**

```ts
import { createApp } from 'vue'
import { createPinia } from 'pinia'

import App from './App.vue'
import router from './router'
import './styles/main.scss'

// 先 pinia 后 router：守卫里 useAuthStore() 依赖已安装的 pinia
createApp(App).use(createPinia()).use(router).mount('#app')
```

- [ ] **Step 6: 覆盖 `src/App.vue`**

```vue
<template>
  <RouterView />
</template>
```

- [ ] **Step 7: 构建验证**

Run: `npm run build`
Expected: 通过

- [ ] **Step 8: 浏览器走查守卫**

`npm run dev`，按序验证：
1. 打开 `http://localhost:5173/` → 自动跳 `/login`，显示 "Login"
2. 访问 `/register` → 显示 "Register"
3. 访问 `/me` → 被守卫重定向回 `/login`
4. DevTools Console 执行 `localStorage.setItem('wc_token','fake')` → 访问 `/me` → 显示 "Me"
5. 继续访问 `/login` → guestOnly 生效，自动跳回 `/me`
6. 执行 `localStorage.removeItem('wc_token')` 后 `/me` 又被挡回 `/login`

- [ ] **Step 9: Commit**

```bash
git add -A && git commit -m "feat: 路由/守卫与 Pinia 会话 store（wc_token/wc_user 持久化）"
```

---

### Task 4: axios 封装、错误码映射与认证 API

**Files:**
- Create: `src/api/http.ts`, `src/api/auth.ts`
- Modify: `src/views/MeView.vue`（占位页加临时探针，Task 7 重写时移除）

**Interfaces:**
- Consumes: `useAuthStore().clear()`（Task 3）、`router`（Task 3）、`TOKEN_KEY/USER_KEY`
- Produces（表单任务依赖）:
  - `class ApiError extends Error { code: number; message: string }`
  - `post<T>(url: string, body?: unknown): Promise<T>`、`get<T>(url: string): Promise<T>`（`api/http.ts`）
  - `login(email, password): Promise<AuthResp>`、`inviteLogin(email, inviteCode): Promise<AuthResp>`、`register(email, password, inviteCode): Promise<AuthResp>`、`logout(): Promise<CommonResp>`、`me(): Promise<MeResp>`（`api/auth.ts`）
  - 行为约定：业务错误 reject `ApiError`（message 已是中文）；HTTP 401 → 清 store+localStorage 并 `router.push('/login')` 后 reject `ApiError(401)`；网络错误 reject `ApiError(-1, '网络异常，请稍后重试')`

- [ ] **Step 1: 写 `src/api/http.ts`**

```ts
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
```

- [ ] **Step 2: 写 `src/api/auth.ts`**

```ts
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
```

- [ ] **Step 3: MeView 占位页加临时探针（覆盖 `src/views/MeView.vue`）**

```vue
<script setup lang="ts">
import { onMounted } from 'vue'

import { login, me } from '@/api/auth'

// 临时探针：验证拦截器与错误映射，Task 7 重写本页时移除
onMounted(() => {
  login('probe@test.dev', 'wrong-password').catch((e) => {
    console.log('[probe] login ->', e.code, e.message)
  })
  me().catch((e) => {
    console.log('[probe] me ->', e.code, e.message)
  })
})
</script>

<template>
  <main class="me-placeholder"><h1>Me</h1></main>
</template>
```

- [ ] **Step 4: 构建验证**

Run: `npm run build`
Expected: 通过

- [ ] **Step 5: 联调验证（需后端）**

后端：`cd /Users/dn/user && make up && make run`（:8888）。
前端 `npm run dev`，DevTools Console 执行 `localStorage.setItem('wc_token','fake')`，访问 `/me`。
Expected（Console）:
- `[probe] login -> 100004 邮箱或密码错误`（HTTP 200 + 业务码被映射）
- `[probe] me -> 401 登录已过期，请重新登录`，随后页面自动跳回 `/login`（fake token 被 401 拦截器清除）
- Network 面板确认请求走 `localhost:5173/api/v1/...`（代理生效，无 CORS 报错）

注：login 探针重复跑多次可能触发后端限流（100006），同样属于正确映射，可换邮箱再试。

- [ ] **Step 6: Commit**

```bash
git add -A && git commit -m "feat: axios 封装（错误码中文映射/401 清会话跳登录）与认证 API"
```

---

### Task 5: 登录页（密码 + 邀请码双区块）

**Files:**
- Create: `src/utils/validate.ts`, `src/components/auth/PasswordSignInForm.vue`, `src/components/auth/InviteCodeForm.vue`
- Modify: `src/views/LoginView.vue`（完整实现）
- Modify: `src/router/index.ts`（范围修订：/me → /home）
- Delete: `src/views/MeView.vue`（Task 4 探针随文件移除）
- Create: `src/views/HomeView.vue`（占位，Task 7 完整实现）

**Interfaces:**
- Consumes: `GothicCard/GothicInput/GothicButton`（Task 2）、`login/inviteLogin`（Task 4）、`useAuthStore().setSession`（Task 3）、`ApiError`
- Produces: `validEmail(v: string): boolean`、`validPassword(pw: string): boolean`（`utils/validate.ts`，RegisterForm 也用）；`/home` 路由与 `HomeView.vue`（Step 0 迁移）

- [ ] **Step 0: 路由迁移 /me → /home（范围修订）**

修改 `src/router/index.ts`：`/me` 路由整段替换为

```ts
    {
      path: '/home',
      name: 'home',
      component: () => import('@/views/HomeView.vue'),
      meta: { requiresAuth: true },
    },
```

守卫中 `return { name: 'me' }` 改为 `return { name: 'home' }`。
删除 `src/views/MeView.vue`（Task 4 的临时探针随文件一并移除），新建占位 `src/views/HomeView.vue`：

```vue
<template>
  <main class="home-placeholder"><h1>Home</h1></main>
</template>
```

验证：`npm run build` 通过。

- [ ] **Step 1: 写 `src/utils/validate.ts`（规则同后端 authx.go）**

```ts
export const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/

export function validEmail(v: string): boolean {
  return EMAIL_RE.test(v.trim())
}

export function validPassword(pw: string): boolean {
  return pw.length >= 8
}
```

- [ ] **Step 2: 写 `src/components/auth/PasswordSignInForm.vue`**

```vue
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

    <GothicInput v-model="form.email" label="EMAIL" placeholder="Email or Username" :error="errors.email" />
    <GothicInput v-model="form.password" label="PASSWORD" type="password" placeholder="Password" :error="errors.password" />

    <div class="pwd-form__row">
      <a class="pwd-form__forgot" @click="forgotTip = true">Forgot your password?</a>
    </div>
    <p v-if="forgotTip" class="pwd-form__tip">功能暂未开放，请联系管理员重置</p>

    <p v-if="errors.form" class="pwd-form__form-error">{{ errors.form }}</p>

    <GothicButton block :loading="loading" @click="submit">SIGN IN</GothicButton>
  </section>
</template>

<style lang="scss" scoped>
.pwd-form {
  &__title {
    margin: 0 0 18px;
    font-size: 15px;
    font-weight: 600;
    letter-spacing: 0.14em;
    text-align: center;
    color: $gold;
    @include gold-glow(4px, 0.25);
  }

  &__row {
    display: flex;
    justify-content: flex-end;
    margin: -4px 0 12px;
  }

  &__forgot {
    font-size: 12px;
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
```

- [ ] **Step 3: 写 `src/components/auth/InviteCodeForm.vue`**

```vue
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

    <GothicInput v-model="form.email" label="EMAIL" placeholder="Email" :error="errors.email" />
    <GothicInput v-model="form.inviteCode" label="INVITATION CODE" placeholder="Invitation Code" :error="errors.inviteCode" />

    <p v-if="errors.form" class="invite-form__form-error">{{ errors.form }}</p>

    <GothicButton block :loading="loading" @click="submit">ENTER WITH INVITE</GothicButton>
  </section>
</template>

<style lang="scss" scoped>
.invite-form {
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
}
</style>
```

- [ ] **Step 4: 写 `src/views/LoginView.vue`（完整版）**

```vue
<script setup lang="ts">
import GothicCard from '@/components/gothic/GothicCard.vue'
import InviteCodeForm from '@/components/auth/InviteCodeForm.vue'
import PasswordSignInForm from '@/components/auth/PasswordSignInForm.vue'
</script>

<template>
  <div class="login-page">
    <GothicCard class="login-page__card">
      <h1 class="login-page__title">CTHULHU POKER</h1>

      <PasswordSignInForm />

      <div class="login-page__divider" aria-hidden="true">
        <span /><i /><span />
      </div>

      <InviteCodeForm />

      <p class="login-page__register">
        <RouterLink to="/register">Register a new account →</RouterLink>
      </p>
    </GothicCard>
  </div>
</template>

<style lang="scss" scoped>
.login-page {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 24px;

  &__card {
    width: 100%;
    max-width: 420px;
  }

  &__title {
    margin: 0 0 26px;
    font-size: 32px;
    letter-spacing: 0.16em;
    text-align: center;
    color: $gold;
    @include gold-glow(8px, 0.45);
  }

  &__divider {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 22px 0;

    span {
      flex: 1;
      height: 1px;

      &:first-child {
        background: linear-gradient(90deg, transparent, $gold-dim);
      }

      &:last-child {
        background: linear-gradient(90deg, $gold-dim, transparent);
      }
    }

    i {
      width: 8px;
      height: 8px;
      background: $gold;
      transform: rotate(45deg);
    }
  }

  &__register {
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
```

- [ ] **Step 5: 构建验证**

Run: `npm run build`
Expected: 通过

- [ ] **Step 6: 浏览器联调走查（需后端）**

`npm run dev`，先在 Console 清掉旧值：`localStorage.clear()`，然后访问 `/login`：
1. 布局对照参考图：金色发光标题、上密码区块、菱形分隔、下邀请码区块、底部注册链接
2. 空提交 → 两处中文就地校验提示；非法邮箱 → "请输入正确的邮箱"
3. 密码登录（已注册邮箱）+ 错误密码 → 按钮转 loading → 显示 "邮箱或密码错误"
4. 邀请码登录（**新邮箱** + `etc/user-api.yaml` 里的有效邀请码）→ 跳 `/home`（占位页）；Console 里 `localStorage.getItem('wc_token')` 非空
5. 无效邀请码 → "邀请码无效"
6. 登录成功后再访问 `/login` → 自动跳 `/home`（guestOnly）
7. "Forgot your password?" 点击 → 显示 "功能暂未开放，请联系管理员重置"

- [ ] **Step 7: Commit**

```bash
git add -A && git commit -m "feat: 登录页（密码+邀请码双区块，表单校验与错误提示）"
```

---

### Task 6: 注册页

**Files:**
- Create: `src/components/auth/RegisterForm.vue`
- Modify: `src/views/RegisterView.vue`（完整实现）

**Interfaces:**
- Consumes: Gothic 组件（Task 2）、`register` API（Task 4）、`setSession`（Task 3）、`validEmail/validPassword`（Task 5）

- [ ] **Step 1: 写 `src/components/auth/RegisterForm.vue`**

```vue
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
    <GothicInput v-model="form.password" label="PASSWORD" type="password" placeholder="At least 8 characters" :error="errors.password" />
    <GothicInput v-model="form.inviteCode" label="INVITATION CODE" placeholder="Invitation Code" :error="errors.inviteCode" />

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
```

- [ ] **Step 2: 写 `src/views/RegisterView.vue`（完整版）**

```vue
<script setup lang="ts">
import GothicCard from '@/components/gothic/GothicCard.vue'
import RegisterForm from '@/components/auth/RegisterForm.vue'
</script>

<template>
  <div class="register-page">
    <GothicCard class="register-page__card">
      <h1 class="register-page__title">CTHULHU POKER</h1>
      <RegisterForm />
    </GothicCard>
  </div>
</template>

<style lang="scss" scoped>
.register-page {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 24px;

  &__card {
    width: 100%;
    max-width: 420px;
  }

  &__title {
    margin: 0 0 26px;
    font-size: 32px;
    letter-spacing: 0.16em;
    text-align: center;
    color: $gold;
    @include gold-glow(8px, 0.45);
  }
}
</style>
```

- [ ] **Step 3: 构建验证**

Run: `npm run build`
Expected: 通过

- [ ] **Step 4: 浏览器联调走查（需后端）**

从 `/login` 点 "Register a new account →" 到 `/register`：
1. 密码输 7 位 → "密码至少 8 位"（不发请求）
2. 新邮箱 + 密码≥8 + 有效邀请码 → 注册成功直接跳 `/home`（占位）
3. 用已注册邮箱再注册 → "该邮箱已注册"（100003）
4. "Go back to Sign In" → 回 `/login`
5. 用刚注册的邮箱在 `/login` 密码登录 → 成功跳 `/me`

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: 注册页（邮箱+密码+邀请码，密码≥8校验）"
```

---

### Task 7: 登录后主页（homepage.png）与 README

**Files:**
- Modify: `src/views/HomeView.vue`（完整实现，覆盖 Task 5 的占位）
- Create: `src/components/home/HomeHeader.vue`, `src/components/home/HeroSection.vue`, `src/components/home/FeatureCards.vue`, `src/components/home/SiteFooter.vue`
- Create: `README.md`

**Interfaces:**
- Consumes: `me/logout`（Task 4）、`useAuthStore()`（Task 3）、Gothic 组件（Task 2）、`/home` 路由（Task 5 Step 0）
- Produces: 登录后主页；顶栏用户区（avatar 色点+昵称+LOGOUT）；ENTER THE TABLE 与导航项占位提示"即将开放"

- [ ] **Step 1: 写 `src/components/home/HomeHeader.vue`**

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'

import { logout } from '@/api/auth'
import GothicButton from '@/components/gothic/GothicButton.vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const loading = ref(false)
const comingSoon = ref('')

const NAV_ITEMS = ['HOME', 'ABOUT', 'GAMEPLAY', 'LURE', 'NEWS', 'CONTACT'] as const

async function onLogout(): Promise<void> {
  loading.value = true
  try {
    await logout()
  } catch {
    // 会话已失效也继续本地清理
  } finally {
    auth.clear()
    loading.value = false
    void router.push('/login')
  }
}
</script>

<template>
  <header class="home-header">
    <nav class="home-header__nav">
      <a
        v-for="item in NAV_ITEMS"
        :key="item"
        class="home-header__link"
        @click="comingSoon = item"
      >{{ item }}</a>
    </nav>

    <div class="home-header__logo" aria-hidden="true">
      <span class="home-header__logo-main">CTHULHU</span>
      <span class="home-header__logo-sub">POKER</span>
    </div>

    <div class="home-header__user">
      <i class="home-header__avatar" :style="{ background: auth.user?.avatar_color || '#5b3a8e' }" />
      <span class="home-header__name">{{ auth.user?.name ?? '…' }}</span>
      <GothicButton variant="outline" :loading="loading" @click="onLogout">LOGOUT</GothicButton>
    </div>
  </header>
  <p v-if="comingSoon" class="home-header__tip">{{ comingSoon }} — 即将开放</p>
</template>

<style lang="scss" scoped>
.home-header {
  position: sticky;
  top: 0;
  z-index: 10;
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  gap: 16px;
  padding: 14px 28px;
  background: rgba(26, 22, 18, 0.92);
  border-bottom: 1px solid $gold-dim;

  &__nav {
    display: flex;
    flex-wrap: wrap;
    gap: 18px;
  }

  &__link {
    font-size: 12px;
    letter-spacing: 0.16em;
    color: $cream;
    cursor: pointer;

    &:hover {
      color: $gold;
    }
  }

  &__logo {
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.1;

    &-main {
      font-size: 20px;
      letter-spacing: 0.2em;
      color: $gold;
      @include gold-glow(6px, 0.4);
    }

    &-sub {
      font-size: 11px;
      letter-spacing: 0.5em;
      color: $purple;
    }
  }

  &__user {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 10px;
  }

  &__avatar {
    width: 14px;
    height: 14px;
    border: 1px solid $gold;
    border-radius: 50%;
  }

  &__name {
    max-width: 120px;
    overflow: hidden;
    font-size: 13px;
    color: $text-muted;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  &__tip {
    position: fixed;
    top: 64px;
    left: 50%;
    z-index: 11;
    margin: 0;
    padding: 8px 18px;
    font-size: 13px;
    color: $gold;
    background: rgba(33, 28, 22, 0.95);
    border: 1px solid $gold-dim;
    border-radius: 4px;
    transform: translateX(-50%);
  }
}
</style>
```

- [ ] **Step 2: 写 `src/components/home/HeroSection.vue`**

```vue
<script setup lang="ts">
import { ref } from 'vue'

import GothicButton from '@/components/gothic/GothicButton.vue'

const tip = ref(false)
</script>

<template>
  <section class="hero">
    <h1 class="hero__title">POKER IS NOT A<br />GAME OF CHANCE.</h1>
    <p class="hero__title hero__title--accent">IT'S A TEST OF SANITY.</p>
    <p class="hero__sub">
      “In the shadows of R'lyeh, every hand could be your last.<br />
      Will you fold, or will you bet your sanity?”
    </p>
    <GothicButton class="hero__cta" @click="tip = true">ENTER THE TABLE</GothicButton>
    <p v-if="tip" class="hero__tip">牌桌系统即将开放</p>
  </section>
</template>

<style lang="scss" scoped>
.hero {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 96px 24px 88px;
  text-align: center;
  // CSS 近似 homepage.png 风暴海洋氛围：紫色天光 + 底部暗潮（不嵌位图）
  background:
    radial-gradient(60% 50% at 50% 0%, rgba(91, 58, 142, 0.35) 0%, transparent 70%),
    radial-gradient(90% 60% at 50% 100%, rgba(20, 26, 34, 0.9) 0%, transparent 70%),
    linear-gradient(180deg, $page-bg 0%, #12100d 100%);

  &__title {
    margin: 0 0 10px;
    font-size: clamp(26px, 5vw, 44px);
    letter-spacing: 0.1em;
    line-height: 1.25;
    color: $cream;

    &--accent {
      color: $purple;
    }
  }

  &__sub {
    margin: 6px 0 30px;
    font-size: 14px;
    font-style: italic;
    line-height: 1.7;
    color: $text-muted;
  }

  &__cta {
    padding: 14px 40px;
    font-size: 15px;
  }

  &__tip {
    margin: 12px 0 0;
    font-size: 13px;
    color: $gold;
  }
}
</style>
```

- [ ] **Step 3: 写 `src/components/home/FeatureCards.vue`**

```vue
<script setup lang="ts">
interface Feature {
  title: string
  text: string
  icon: 'cards' | 'eye' | 'book'
}

const FEATURES: Feature[] = [
  {
    title: 'COSMIC HORROR POKER',
    text: 'Classic poker with a twisted twist—play against eldritch opponents and win (or lose) your mind.',
    icon: 'cards',
  },
  {
    title: 'SANITY IS YOUR CURRENCY',
    text: 'Manage your sanity, bluff your foes, and the game will test you.',
    icon: 'eye',
  },
  {
    title: 'UNVEIL THE MYTHOS',
    text: 'Discover hidden lore and ancient secrets as you play—every hand reveals a piece of the puzzle.',
    icon: 'book',
  },
]
</script>

<template>
  <section class="features">
    <article v-for="f in FEATURES" :key="f.title" class="features__card">
      <span class="features__icon" aria-hidden="true">
        <svg
          v-if="f.icon === 'cards'"
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <rect x="3" y="5" width="11" height="15" rx="1.5" />
          <path d="M16 3.5 21 5l-3 14" />
        </svg>
        <svg
          v-else-if="f.icon === 'eye'"
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
          <circle cx="12" cy="12" r="3" />
        </svg>
        <svg
          v-else
          viewBox="0 0 24 24"
          width="30"
          height="30"
          fill="none"
          stroke="currentColor"
          stroke-width="1.5"
          stroke-linecap="round"
          stroke-linejoin="round"
        >
          <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
          <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
        </svg>
      </span>
      <h2 class="features__title">{{ f.title }}</h2>
      <p class="features__text">{{ f.text }}</p>
    </article>
  </section>
</template>

<style lang="scss" scoped>
.features {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 24px;
  max-width: 1080px;
  padding: 56px 24px 72px;
  margin: 0 auto;

  @media (max-width: 860px) {
    grid-template-columns: 1fr;
  }

  &__card {
    padding: 30px 24px;
    text-align: center;
    background: rgba(42, 36, 29, 0.6);
    border: 1px solid $gold-dim;
    border-radius: 8px;
    transition: border-color 0.2s, box-shadow 0.2s;

    &:hover {
      border-color: $gold;
      box-shadow: 0 0 14px rgba(212, 175, 55, 0.2);
    }
  }

  &__icon {
    display: inline-flex;
    margin-bottom: 14px;
    color: $gold;
  }

  &__title {
    margin: 0 0 10px;
    font-size: 15px;
    letter-spacing: 0.14em;
    color: $gold;
  }

  &__text {
    margin: 0;
    font-size: 13px;
    line-height: 1.7;
    color: $text-muted;
  }
}
</style>
```

- [ ] **Step 4: 写 `src/components/home/SiteFooter.vue`**

```vue
<template>
  <footer class="site-footer">
    <span class="site-footer__label">FOLLOW US</span>
    <i class="site-footer__divider" aria-hidden="true" />
    <span class="site-footer__label">JOIN THE COMMUNITY</span>
  </footer>
</template>

<style lang="scss" scoped>
.site-footer {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 18px;
  padding: 26px 24px;
  border-top: 1px solid $gold-dim;

  &__label {
    font-size: 11px;
    letter-spacing: 0.22em;
    color: $text-muted;
  }

  &__divider {
    width: 6px;
    height: 6px;
    background: $gold;
    transform: rotate(45deg);
  }
}
</style>
```

- [ ] **Step 5: 写 `src/views/HomeView.vue`（完整版，覆盖占位）**

```vue
<script setup lang="ts">
import { onMounted, ref } from 'vue'

import { me } from '@/api/auth'
import FeatureCards from '@/components/home/FeatureCards.vue'
import HomeHeader from '@/components/home/HomeHeader.vue'
import HeroSection from '@/components/home/HeroSection.vue'
import SiteFooter from '@/components/home/SiteFooter.vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const loadError = ref('')

// token 闭环：进入主页刷新一次用户信息；401 由拦截器跳登录
onMounted(async () => {
  try {
    const resp = await me()
    auth.setUser(resp.user)
  } catch {
    loadError.value = '用户信息加载失败，请刷新重试'
  }
})
</script>

<template>
  <div class="home-page">
    <HomeHeader />
    <p v-if="loadError" class="home-page__error">{{ loadError }}</p>
    <HeroSection />
    <FeatureCards />
    <SiteFooter />
  </div>
</template>

<style lang="scss" scoped>
.home-page {
  min-height: 100vh;

  &__error {
    margin: 0;
    padding: 10px 24px;
    font-size: 13px;
    text-align: center;
    color: $error;
  }
}
</style>
```

- [ ] **Step 6: 写 `README.md`**

```markdown
# web-console —— CTHULHU POKER 前端（Vue 3）

哥特风前端：登录（密码/邀请码双区块）+ 注册 + 登录后主页（顶栏/Hero/特性卡/Footer）。
设计文档：`docs/superpowers/specs/2026-08-19-login-frontend-design.md`
参考图：`login.png`（登录页）、`homepage.png`（主页，不入库）
后端：`/Users/dn/user`（go-zero，:8888）

## 快速开始

```bash
npm install   # 网络受限时：npm install --registry=https://registry.npmmirror.com
npm run dev   # :5173，/api 代理到 http://localhost:8888
```

后端（另开终端）：

```bash
cd /Users/dn/user
make up       # mysql(13306) + redis(16379)
make run      # :8888
```

有效邀请码见后端 `etc/user-api.yaml` 的 `InviteCodes`。

## 命令

- `npm run dev` 开发服务器
- `npm run build` 类型检查（vue-tsc）+ 生产构建
- `npm run preview` 预览构建产物
```

- [ ] **Step 7: 构建验证**

Run: `npm run build`
Expected: 通过

- [ ] **Step 8: 全量验收（spec §9 修订版，需后端）**

`npm run dev` 逐条走查：
1. 注册：email + 密码≥8 + 有效邀请码 → 成功跳 `/home`，顶栏显示昵称/头像色点
2. 密码登录 → 成功跳 `/home`；错误密码 → "邮箱或密码错误"（100004）
3. 邀请码登录（新邮箱）→ 成功即注册跳 `/home`（后端 `is_new_user=true`）
4. 无效邀请码 → "邀请码无效"（100002）；未登录访问 `/home` → 跳 `/login`；顶栏 LOGOUT → 回 `/login` 且 `wc_token/wc_user` 清空，回访 `/home` 被挡
5. ENTER THE TABLE 与导航项 → "即将开放"提示；Network 里 `/users/me` 被调用（token 闭环）
6. UI 对照走查：登录页对照 `login.png`（布局/配色/双区块/金边），主页对照 `homepage.png`（顶栏/Hero/三卡/Footer）

- [ ] **Step 9: Commit**

```bash
git add -A && git commit -m "feat: 登录后主页（顶栏/Hero/特性卡/Footer）与 README"
```

---

## Self-Review 记录

- **Spec 覆盖**：§2 栈→Task 1；§3 结构→Task 1-5 文件全集；§4 路由/守卫→Task 3；§5 页面 UI→Task 2（调色板/组件）、5（登录）、6（注册）、7（用户页）；§6 API/拦截器/错误映射→Task 1（代理）、4；§7 store→Task 3；§8 校验→Task 5/6；§9 验收→各任务走查 + Task 7 全量。无缺口。
- **占位符扫描**：无 TBD/TODO；探针代码标注了移除时机（Task 7 Step 1 覆盖）。
- **类型一致性**：`setSession(token, user)`/`setUser`/`clear` 全文一致；`ApiError{code,message}` 一致；`inviteLogin(email, inviteCode)` 定义与调用一致（请求体序列化为 `invite_code`）；`AuthResp/MeResp/CommonResp` 与后端 types.go 字段一一对应。
