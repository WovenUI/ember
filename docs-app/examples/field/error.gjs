import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';

<template>
  <Field @label="Monthly rent" @status="error" @hint="Rent must be greater than 0">
    <Input @value="-100" />
  </Field>
</template>
