import List from '@wovenui/ember/components/list';

const amenities = [
  { label: 'Parking bay', icon: '✓' },
  { label: 'Pool access', icon: '✓' },
  { label: 'Gym', icon: '✓' },
];

<template>
  <List @items={{amenities}} />
</template>
