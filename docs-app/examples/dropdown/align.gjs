import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Align start"
    @ariaLabel="Align start"
    @align="start"
  />
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Align center"
    @ariaLabel="Align center"
    @align="center"
  />
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Align end"
    @ariaLabel="Align end"
    @align="end"
  />
</template>
