import Select from '@wovenui/ember/components/select';

const types = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Select
    @disabled={{true}}
    @options={{types}}
    @placeholder="Disabled"
    aria-label="Property type"
  />
</template>
