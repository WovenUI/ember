import Field from '@wovenui/ember/components/field';
import Select from '@wovenui/ember/components/select';
import Dropdown from '@wovenui/ember/components/dropdown';
import Checkbox from '@wovenui/ember/components/checkbox';
import Toggle from '@wovenui/ember/components/toggle';

const regions = [
  { value: 'south-congress', label: 'South Congress' },
  { value: 'downtown', label: 'Downtown Austin' },
  { value: 'mueller', label: 'Mueller' },
];

const statuses = [
  { value: '', label: 'All' },
  { value: 'active', label: 'Active' },
  { value: 'archived', label: 'Archived' },
];

<template>
  <Field @label="Region" @status="error" @hint="Choose a region">
    <Select @options={{regions}} @placeholder="Choose a region" />
  </Field>
  <Field @label="Status" @status="error" @hint="Choose a status">
    <Dropdown @align="start" @options={{statuses}} @placeholder="All" />
  </Field>
  <Field @label="Terms" @status="error" @hint="Accept the terms to continue">
    <Checkbox @label="I accept the terms" />
  </Field>
  <Field @label="Notify tenants" @status="warning" @hint="Tenants will not hear about rent changes">
    <Toggle @checked={{false}} />
  </Field>
</template>
