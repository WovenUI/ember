import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown
    @options={{propertyTypeOptions}}
    @placeholder="Search from 2 options"
    @ariaLabel="Property type"
    @searchThreshold={{2}}
    @searchPlaceholder="Filter types"
  />
</template>
