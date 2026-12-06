import Dropdown from '@wovenui/ember/components/dropdown';

const iconOptions = [
  { value: 'villa', label: 'Villa', icon: '🏡' },
  { value: 'apartment', label: 'Apartment', icon: '🏢' },
  { value: 'office', label: 'Office', icon: '🏬', disabled: true },
];

<template>
  <Dropdown @options={{iconOptions}} @placeholder="With icons" @ariaLabel="Property type" />
</template>
