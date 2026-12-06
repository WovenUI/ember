import Select from '@wovenui/ember/components/select';

const types = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Select @size="sm" @options={{types}} @placeholder="Small" aria-label="Property type, small" />
  <Select @options={{types}} @placeholder="Default" aria-label="Property type, default" />
  <Select @size="lg" @options={{types}} @placeholder="Large" aria-label="Property type, large" />
</template>
