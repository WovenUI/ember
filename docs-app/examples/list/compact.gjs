import List from '@wovenui/ember/components/list';

const units = [
  'Riverside Tower, Unit 1204',
  'Downtown Loft, Unit 802',
  'Maple Residence, Unit 15A',
];

<template>
  <List @items={{units}} @compact={{true}} />
</template>
