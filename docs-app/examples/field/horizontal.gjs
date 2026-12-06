import Field from '@wovenui/ember/components/field';
import Select from '@wovenui/ember/components/select';

const regions = [
  { value: 'south-congress', label: 'South Congress' },
  { value: 'downtown', label: 'Downtown Austin' },
  { value: 'mueller', label: 'Mueller' },
];

<template>
  <Field @label="Region" @horizontal={{true}}>
    <Select @options={{regions}} @placeholder="Choose a region" />
  </Field>
</template>
