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
