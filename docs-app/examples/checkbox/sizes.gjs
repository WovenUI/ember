import Checkbox from '@wovenui/ember/components/checkbox';

<template>
  <Checkbox @size="sm" @checked={{true}} @label="Small" />
  <Checkbox @checked={{true}} @label="Default" />
  <Checkbox @size="lg" @checked={{true}} @label="Large" />
</template>
