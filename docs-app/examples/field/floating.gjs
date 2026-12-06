import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';
import Select from '@wovenui/ember/components/select';
import Textarea from '@wovenui/ember/components/textarea';
import Autocomplete from '@wovenui/ember/components/autocomplete';

const regions = [
  { value: 'south-congress', label: 'South Congress' },
  { value: 'downtown', label: 'Downtown Austin' },
  { value: 'mueller', label: 'Mueller' },
];

const buildings = [
  { id: '1', name: 'Riverside Tower' },
  { id: '2', name: 'Bay Square' },
];

<template>
  <Field @placeholder="Property name" @hint="Shown to tenants on the portal">
    <Input />
  </Field>
  <Field @placeholder="Region" as |f|>
    <Select @options={{regions}} @placeholder={{f.placeholder}} />
  </Field>
  <Field @placeholder="Notes">
    <Textarea />
  </Field>
  <Field @placeholder="Building" @status="error" @hint="Choose a building" as |f|>
    <Autocomplete @options={{buildings}} @placeholder={{f.placeholder}} />
  </Field>
</template>
