import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';

<template>
  <Field
    @label="Lease registration reference"
    @tooltip="For example, a city or county lease record, or your local government lease registry number."
  >
    <Input @placeholder="TR-2026-00001" />
  </Field>
</template>
