import Dot from '@wovenui/ember/components/dot';

<template>
  <span class="woven-row">
    <Dot aria-hidden="true" />
    <span class="wu-text sm">Default</span>
  </span>
  <span class="woven-row">
    <Dot @variant="brand" aria-hidden="true" />
    <span class="wu-text sm">Brand</span>
  </span>
  <span class="woven-row">
    <Dot @variant="success" aria-hidden="true" />
    <span class="wu-text sm">Success</span>
  </span>
  <span class="woven-row">
    <Dot @variant="warning" aria-hidden="true" />
    <span class="wu-text sm">Warning</span>
  </span>
  <span class="woven-row">
    <Dot @variant="danger" aria-hidden="true" />
    <span class="wu-text sm">Danger</span>
  </span>
  <span class="woven-row">
    <Dot @variant="info" aria-hidden="true" />
    <span class="wu-text sm">Info</span>
  </span>
</template>
