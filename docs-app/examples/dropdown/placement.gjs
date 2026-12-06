import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Default"
    @ariaLabel="Default placement"
  />
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="End edge"
    @ariaLabel="End placement"
    @placement="end"
  />
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Opens upward"
    @ariaLabel="Up placement"
    @placement="up"
  />
</template>
