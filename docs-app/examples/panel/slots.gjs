import Panel from '@wovenui/ember/components/panel';
import Button from '@wovenui/ember/components/button';

<template>
  <Panel @title="Unit maintenance">
    <:body>
      <p class="wu-text sm muted">Named body and footer blocks, the same shape as a card.</p>
    </:body>
    <:footer>
      <Button @size="sm" @text="Cancel" />
      <Button @variant="brand" @size="sm" @text="Save" />
    </:footer>
  </Panel>
</template>
