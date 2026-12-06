import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown @options={{propertyTypeOptions}} @placeholder="Disabled" @ariaLabel="Property type" @disabled={{true}} />
</template>
