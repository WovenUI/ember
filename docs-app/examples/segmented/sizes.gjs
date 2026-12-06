import Segmented from '@wovenui/ember/components/segmented';

const options = [
  { id: 'day', label: 'Day' },
  { id: 'week', label: 'Week' },
  { id: 'month', label: 'Month' },
  { id: 'year', label: 'Year', disabled: true },
];

<template>
  <div class="flex col gap-4">
    <Segmented @options={{options}} @size="sm" />
    <Segmented @options={{options}} />
    <Segmented @options={{options}} @size="lg" />
  </div>
</template>
