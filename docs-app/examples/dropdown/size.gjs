import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

<template>
  <Dropdown @options={{propertyTypeOptions}} @placeholder="Small" @ariaLabel="Property type" @size="sm" />
</template>
