import Select from '@wovenui/ember/components/select';

const types = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Select
    @options={{types}}
    @placeholder="Choose a property type"
    aria-label="Property type"
  />
</template>
