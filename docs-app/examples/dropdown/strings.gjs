import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown @options={{propertyTypeOptions}} @placeholder="No search (3 options)" @ariaLabel="Property type" />
</template>
