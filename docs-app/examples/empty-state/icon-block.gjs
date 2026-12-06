import EmptyState from '@wovenui/ember/components/empty-state';
import Icon from '@wovenui/ember/components/icon';

<template>
  <EmptyState @title="Nothing to review" @description="Documents you upload will appear here.">
    <:icon><Icon @icon="tray" /></:icon>
  </EmptyState>
</template>
