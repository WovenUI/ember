import Checkbox from '@wovenui/ember/components/checkbox';

<template>
  <Checkbox @checked={{true}} @disabled={{true}} @label="Disabled checked" />
  <Checkbox @disabled={{true}} @label="Disabled unchecked" />
</template>
