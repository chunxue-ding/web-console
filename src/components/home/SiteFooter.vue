<template>
  <footer class="site-footer">
    <div class="site-footer__group">
      <span class="site-footer__label">FOLLOW US</span>
      <span class="site-footer__social">◉</span><span class="site-footer__social">◆</span><span class="site-footer__social">✦</span>
    </div>
    <div class="site-footer__emblem" aria-hidden="true">☽</div>
    <span class="site-footer__label">JOIN OUR COMMUNITY</span>
  </footer>
</template>

<style lang="scss" scoped>
.site-footer {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 18px;
  min-height: 94px;
  padding: 18px 8vw;
  background: #040b0b;
  border-top: 2px solid #76572f;

  &__group {
    display: flex;
    align-items: center;
    gap: 14px;
    margin-right: auto;
  }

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

  &__social {
    display: grid;
    place-items: center;
    width: 30px;
    height: 30px;
    color: #b5955b;
    border: 1px solid #73552f;
    border-radius: 50%;
  }

  &__emblem {
    display: grid;
    place-items: center;
    width: 64px;
    height: 64px;
    margin: -42px auto -20px;
    font-size: 30px;
    color: #b58d50;
    background: #071010;
    border: 2px solid #76572f;
    border-radius: 50%;
    box-shadow: 0 0 0 6px #040b0b;
  }

  > .site-footer__label {
    margin-left: auto;
  }

  @media (max-width: 650px) {
    flex-direction: column;
    gap: 14px;
    padding-block: 28px;

    &__group,
    > .site-footer__label {
      margin: 0;
    }

    &__emblem {
      display: none;
    }
  }
}
</style>
