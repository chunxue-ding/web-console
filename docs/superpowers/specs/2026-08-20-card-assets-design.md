# 新卡牌资源接入设计

日期:2026-08-20
分支:feat/login-frontend

## 背景

设计师重新导出了 53 张卡牌图,放在仓库根部 `cards/`(未入库,与 `source/` 同为原始物料):

- `card_r{0-3}_c{0-12}.png`:52 张牌面。r0=黑桃、r1=红桃、r2=方块、r3=梅花;c0=A、c1=2 … c12=K
- `back.png`:卡背,1024×1536(3.8MB),深紫底(#1a0a2e 外缘 / #2d1b4a 内侧)+ 金色雕花边框(左右各约占宽 5%)+ 中央克苏鲁触手
- 牌面尺寸 131×221(宽高比 0.593),单张约 82KB

后端枚举已核对(`~/card/internal/poker/poker.go`):
`Suit`: Clubs=0, Diamonds=1, Hearts=2, Spades=3;`Rank`: 2–14(A=14)。

当前实现:`PlayingCard.vue` 是唯一卡牌图引用点,拼 `/cards/${suit}_${rank}.png` 读
`public/cards/`(52 张旧图,122×199,语义命名)。`/cards/` 路径无缓存头,换图后浏览器缓存不失效。

## 决策

1. **资源走 Vite 管线**:新图拷入 `src/assets/cards/`(保留 `card_r0_c0` 原名),
   `PlayingCard.vue` 用 `import.meta.glob` 建映射。构建后拿 hash 文件名,自动落
   `dist/assets/` 享受 nginx 30 天长缓存;以后重新导出覆盖文件,换图后缓存自动失效。
   删除 `public/cards/`。
2. **卡背缩放 + contain**:`back.png` 等比缩到高 442px(≈295×442,retina 2x),
   体积 3.8MB → 预计几百 KB。比例保持 0.667,与容器 0.6 不一致,若用现有
   `object-fit: cover` 会左右各裁 ~5.5%,金色边框必被裁伤。因此卡背改
   `object-fit: contain`,容器底色设为卡背外缘同款深紫 `#1a0a2e`,信箱区域与图边无缝。

## 映射关系

后端 `(suit, rank)` → 文件名:

- `r = 3 - suit`(0=♣→r3,1=♦→r2,2=♥→r1,3=♠→r0,恰好反序)
- `c = (rank - 1) % 13`(2→c1 … K=13→c12,A=14→c0)
- 卡背(或无牌):`back.png`

## 变更清单

1. **物料操作**(一次性):
   - `sips --resampleHeight 442` 缩放 `cards/back.png`
   - 52 张牌面原名 + 缩放后 back.png 拷入 `src/assets/cards/`
   - `git rm public/cards/`
   - 仓库根部 `cards/` 保持原样,不入库
2. **`src/components/game/PlayingCard.vue`**(唯一代码改动):
   - `import.meta.glob` eager 加载 `src/assets/cards/*.png`,得到 文件名→URL 映射
   - `assetUrl` 改为查表:`card_r${3 - suit}_c${(rank - 1) % 13}.png` / `back.png`
   - 保留 `imageFailed` 文字兜底(rank+suit)与 alt 逻辑
   - CSS:卡背态容器背景 `#d8c8a9` → `#1a0a2e`,img `object-fit: contain`;
     牌面维持 `cover`(0.593 vs 0.6,裁切 <1.5%,忽略)
3. **不动**:GameView、nginx 配置、后端。

## 验证

- `npm run build`:dist/assets 出现 53 张 hash 化卡图,public/cards 不再存在
- 本地起 dev 开一局:自己手牌、公共牌、对手暗牌(卡背金边完整、无信箱色差)、结算均正常
- 牌面 URL 直访无 404(暗抽 52 张中的代表张:四花色各抽 A/2/10/K + back)

## 不做(明确排除)

- pngquant 等二次压缩(总量 ~4.3MB + 30 天缓存,可接受;如后续嫌大再优化)
- 卡背裁成 0.6 比例(会伤金边,已否决)
- 改缓存策略 / nginx 规则(hash 文件名已解决缓存失效)
