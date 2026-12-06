import Panel from '@wovenui/ember/components/panel';
import Badge from '@wovenui/ember/components/badge';

<template>
  <Panel>
    <:header>
      <h3 class="wu-panel-title">Custom header</h3>
      <Badge @variant="info" @value={{3}} />
    </:header>
    <:body>Body content.</:body>
  </Panel>
</template>
