import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';

<template>
  <Field @label="Property name" @required={{true}}>
    <Input @placeholder="Riverside Tower" />
  </Field>
</template>
