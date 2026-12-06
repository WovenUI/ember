import Card from '@wovenui/ember/components/card';
import Tag from '@wovenui/ember/components/tag';

<template>
  <Card>
    <:header>
      <h3 class="wu-card-title">Custom header</h3>
      <Tag @variant="success" @text="Active" />
    </:header>
    <:body>Body content.</:body>
  </Card>
</template>
