import Card from '@wovenui/ember/components/card';
import Button from '@wovenui/ember/components/button';

<template>
  <Card @title="Occupancy" @subtitle="This month">
    <:body>
      <p class="wu-text sm muted">Named-block body content.</p>
    </:body>
    <:footer>
      <Button @size="sm" @text="View report" />
    </:footer>
  </Card>
</template>
