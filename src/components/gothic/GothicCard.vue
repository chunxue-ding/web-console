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
