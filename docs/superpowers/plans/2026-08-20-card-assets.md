# 新卡牌资源接入 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 把 `cards/` 下重新导出的 53 张卡牌图接入前端,替换 `public/cards/` 旧图,走 Vite 资源管线(hash 文件名 + 30 天缓存)。

**Architecture:** 资源拷入 `src/assets/cards/` 保留 `card_r{0-3}_c{0-12}.png` + `back.png` 原名;`PlayingCard.vue`(全项目唯一卡牌图引用点)用 `import.meta.glob` eager 建立 文件名→hash URL 映射,按 `r = 3 - suit`、`c = (rank - 1) % 13` 查表;卡背 `object-fit: contain` + 容器底色 `#1a0a2e`(卡背外缘同款深紫)保金边不裁。最后删除 `public/cards/`。

**Tech Stack:** Vue 3 `<script setup>` + TS、Vite 6(`import.meta.glob`)、SCSS。无测试框架,验证 = `npm run build`(`vue-tsc --noEmit && vite build`)+ 构建产物 shell 断言 + dev 手工视觉检查。

**Spec:** `docs/superpowers/specs/2026-08-20-card-assets-design.md`

## Global Constraints

- 不新增任何 npm 依赖(不引 vitest/pngquant 等)
- 资源文件名保留原始 `card_r*_c*.png` / `back.png`,不重命名
- 每个任务结束时 `npm run build` 必须通过(现有质量门)
- 仓库根部的 `cards/` 与 `source/` 是设计原始物料:不删除、不 `git add`
- 后端枚举:`Suit` 0=Clubs 1=Diamonds 2=Hearts 3=Spades;`Rank` 2–14(A=14)
- 提交遵循 Conventional Commits(仓库有 commit-msg hook 校验)

---

### Task 1: 卡牌资源入库 src/assets/cards

**Files:**
- Create: `src/assets/cards/card_r0_c0.png` … `card_r3_c12.png`(52 张,从仓库根部 `cards/` 原名拷贝)
- Create: `src/assets/cards/back.png`(根部 `cards/back.png` 等比缩放到高 442px 后的副本)

**Interfaces:**
- Consumes: 仓库根部 `cards/` 里的 53 张原始图(只读)
- Produces: `src/assets/cards/` 目录,含且仅含 53 个 png(52 张 `card_r*_c*.png` + 1 张 `back.png`,back 尺寸 295×442)。Task 2 的 glob 依赖此命名。

- [ ] **Step 1: 拷贝 52 张牌面(原名)**

```bash
mkdir -p src/assets/cards
cp cards/card_r*_c*.png src/assets/cards/
```

- [ ] **Step 2: 卡背等比缩放到高 442px 后入库**

```bash
sips --resampleHeight 442 cards/back.png --out src/assets/cards/back.png
```

1024×1536 等比缩到高 442 → 宽 295,体积预计从 3.8MB 降到几百 KB。

- [ ] **Step 3: 验证数量与尺寸**

```bash
ls src/assets/cards | wc -l
ls src/assets/cards/back.png
sips -g pixelWidth -g pixelHeight src/assets/cards/back.png
du -h src/assets/cards/back.png
```

Expected: `53`;文件存在;`pixelWidth: 295`、`pixelHeight: 442`;体积远小于 3.8MB(预计 <1MB)。

- [ ] **Step 4: 构建不受影响**

```bash
npm run build
```

Expected: vue-tsc 与 vite build 均通过(新 png 未被引用,不影响构建;默认 `assetsInlineLimit` 4KB,82KB 的图不会被内联)。

- [ ] **Step 5: Commit**

```bash
git add src/assets/cards
git commit -m "chore: add re-exported card assets under src/assets"
```

---

### Task 2: PlayingCard.vue 切换到 glob 资源映射

**Files:**
- Modify: `src/components/game/PlayingCard.vue`(script 全部替换为下方代码;template 不动;style 增加卡背分支)

**Interfaces:**
- Consumes: Task 1 的 `src/assets/cards/*.png`;`PokerCard { rank: number, suit: number }`(来自 `@/api/game`,已存在)
- Produces: 无对外接口(组件 props 不变:`card?`、`hidden?`、`compact?`)。GameView 无需改动。

- [ ] **Step 1: 替换 `<script setup>` 块**

将 `src/components/game/PlayingCard.vue` 的整个 `<script setup lang="ts">…</script>` 替换为:

```vue
<script setup lang="ts">
import { computed, ref, watch } from 'vue'

import type { PokerCard } from '@/api/game'

const props = defineProps<{
  card?: PokerCard
  hidden?: boolean
  compact?: boolean
}>()

const imageFailed = ref(false)
const symbols = ['♣', '♦', '♥', '♠'] as const

// src/assets/cards:card_r{0-3}_c{0-12}.png(r0=♠ r1=♥ r2=♦ r3=♣;c0=A … c12=K)+ back.png。
// 后端 Suit 0=♣ 1=♦ 2=♥ 3=♠ → r = 3 - suit;Rank 2-14(A=14)→ c = (rank - 1) % 13。
const cardImages = Object.fromEntries(
  Object.entries(import.meta.glob('@/assets/cards/*.png', { eager: true, import: 'default' })).map(
    ([path, url]) => [path.split('/').pop() as string, url as string],
  ),
) as Record<string, string>

const rankLabel = computed(() => {
  if (!props.card) return ''
  return ({ 11: 'J', 12: 'Q', 13: 'K', 14: 'A' } as Record<number, string>)[props.card.rank] ?? String(props.card.rank)
})

const assetUrl = computed(() => {
  if (props.hidden || !props.card) return cardImages['back.png']
  return cardImages[`card_r${3 - props.card.suit}_c${(props.card.rank - 1) % 13}.png`]
})

const isRed = computed(() => props.card?.suit === 1 || props.card?.suit === 2)

watch(() => [props.card?.rank, props.card?.suit, props.hidden], () => {
  imageFailed.value = false
})
</script>
```

与旧版的差异:删掉 `suits` 数组与 URL 字符串拼接,改为 glob 查表;`symbols`/`rankLabel`/`isRed`/`imageFailed` 兜底逻辑原样保留。查不到的 key 返回 `undefined`,`<img src="undefined">` 会触发 `@error` 走既有文字兜底。

- [ ] **Step 2: style 增加卡背分支**

在 `.playing-card { … }` 内、`&--compact { … }` 块之后插入:

```scss
  &--back {
    background: #1a0a2e;

    img {
      object-fit: contain;
    }
  }
```

`.playing-card--back img` 与现有 `.playing-card img` 特异性相等(均为一类一元素),二者靠源码顺序决胜——`&--back` 块必须放在纯 `img` 规则**之后**,`object-fit: contain` 才对卡背生效(原稿"特异性更高"的说法是错的;执行时按此修正,编译产物已验证顺序)。卡背用 contain(0.667 的图进 0.6 容器,左右信箱区露 `#1a0a2e`,与卡背外缘同色);牌面维持 cover(0.593 vs 0.6,裁切 <1.5%)。

- [ ] **Step 3: 构建并断言产物**

```bash
npm run build
ls dist/assets | grep -c '^card_r'
ls dist/assets | grep -c '^back-'
```

(Vite 6 默认产物名是 `原名-[hash].png` 短横线分隔,如 `back-3Dwn0uco.png`;`^back-` 避免误计 `login-source/background.png` 的产物。原写法 `^back\.` 假设了点分隔,是计划笔误,执行时已修正。)

Expected: build 通过;`52`;`1`(Vite 产物名为 `原名.[hash].png`)。

- [ ] **Step 4: 抽查映射正确性(hash 文件名可变,按内容断言)**

```bash
ls dist/assets | grep '^card_r0_c0'
ls dist/assets | grep '^card_r3_c12'
```

Expected: 各命中 1 个文件(A♠ 与 K♣ 的资源存在于产物)。

- [ ] **Step 5: Commit**

```bash
git add src/components/game/PlayingCard.vue
git commit -m "feat: render cards from bundled asset map"
```

---

### Task 3: 移除旧 public/cards 并终验

**Files:**
- Delete: `public/cards/`(52 张旧图,整目录)

**Interfaces:**
- Consumes: Task 2 已上线 glob 渲染(`/cards/` 路径引用已清零)
- Produces: 无

- [ ] **Step 1: 确认旧路径引用已清零**

```bash
grep -rnE "['\"\`]/cards" src index.html
```

Expected: 无输出(只匹配引号紧跟 `/cards` 的 public URL 形式;Task 2 的 glob 写法是 `'@/assets/cards/*.png'`,引号后是 `@`,不会误匹配)。

- [ ] **Step 2: 删除旧图并构建**

```bash
git rm -r public/cards
npm run build
ls dist/cards 2>&1
ls dist/assets | grep -c '^card_r'
```

Expected: build 通过;`dist/cards` 不存在("No such file or directory");`52`。

- [ ] **Step 3: dev 手工视觉检查**

后端按 CLAUDE.md 起本地 8888/8890,然后:

```bash
npm run dev
```

浏览器走一局三人局,逐项确认:
1. 自己手牌、公共牌显示新牌面,无文字兜底(不出现大号 rank+suit 字样)
2. 对手暗牌卡背:金色雕花边框完整无裁切、左右信箱区与卡背同色无色差、无 3.8MB 大图加载卡顿
3. 抽查花色映射:A♠(后端 suit=3, rank=14)显示黑桃 A、K♣(suit=0, rank=13)显示梅花 K、红牌(♦/♥)为红色系美术
4. 结算界面牌面正常、控制台无 404

- [ ] **Step 4: Commit**

```bash
git commit -m "chore: remove legacy public card assets"
```

(`git rm` 已暂存,无需再 add。)
