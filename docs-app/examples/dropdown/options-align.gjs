import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Centered options"
    @ariaLabel="Property type"
    @align="end"
    @optionsAlign="center"
  />
</template>
