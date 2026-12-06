import Button from '@wovenui/ember/components/button';

<template>
  <Button @variant="brand">
    <:icon>
      <svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true">
        <circle cx="7" cy="7" r="6" fill="none" stroke="currentColor" stroke-width="2" />
      </svg>
    </:icon>
    <:default>Custom icon</:default>
  </Button>
</template>
