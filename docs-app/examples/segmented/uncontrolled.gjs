import Segmented from '@wovenui/ember/components/segmented';

const options = [
  { id: 'day', label: 'Day' },
  { id: 'week', label: 'Week' },
  { id: 'month', label: 'Month' },
  { id: 'year', label: 'Year', disabled: true },
];

<template>
  <Segmented @options={{options}} />
</template>
