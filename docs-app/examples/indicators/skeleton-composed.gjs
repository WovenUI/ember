import Skeleton from '@wovenui/ember/components/skeleton';

<template>
  <div class="flex col gap-3" aria-busy="true">
    <span class="sr-only">Loading</span>
    <div class="woven-row">
      <Skeleton @shape="circle" />
      <Skeleton @shape="text" @width="50" />
    </div>
    <Skeleton @lines={{2}} />
  </div>
</template>
