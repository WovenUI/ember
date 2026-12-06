import Field from '@wovenui/ember/components/field';
import Dropdown from '@wovenui/ember/components/dropdown';

const statuses = [
  { value: '', label: 'All' },
  { value: 'active', label: 'Active' },
  { value: 'archived', label: 'Archived' },
];

<template>
  <Field @label="Status">
    <Dropdown @align="start" @options={{statuses}} @placeholder="All" />
  </Field>
</template>
