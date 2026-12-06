import Card from '@wovenui/ember/components/card';
import Button from '@wovenui/ember/components/button';

<template>
  <Card>
    <:body>
      <h3 class="wu-card-title">
        <a class="wu-card-link" href="#card-slots">Riverside Tower</a>
      </h3>
      <p class="wu-text sm muted">The whole card is one link target.</p>
    </:body>
    <:footer>
      <Button @size="sm" @text="Save to shortlist" />
    </:footer>
  </Card>
</template>
