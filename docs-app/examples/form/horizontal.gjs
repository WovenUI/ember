import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';
import Select from '@wovenui/ember/components/select';

const kinds = [
  { value: 'apartment', label: 'Apartment' },
  { value: 'villa', label: 'Villa' },
  { value: 'office', label: 'Office' },
];

<template>
  <div class="flex col gap-1">
    <Field @label="City" @horizontal={{true}}>
      <Input @value="Austin" />
    </Field>
    <Field @label="Property kind" @horizontal={{true}}>
      <Select @options={{kinds}} @placeholder="Choose the property kind" />
    </Field>
    <Field @label="Monthly rent" @horizontal={{true}} @status="error" @hint="Enter a rent greater than 0">
      <Input @type="number" @value="0" />
    </Field>
  </div>
</template>
