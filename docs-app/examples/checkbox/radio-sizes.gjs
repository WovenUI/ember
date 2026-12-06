import Radio from '@wovenui/ember/components/radio';

<template>
  <Radio @name="radio-size-sm" @size="sm" @checked={{true}} @label="Small" />
  <Radio @name="radio-size-md" @checked={{true}} @label="Default" />
  <Radio @name="radio-size-lg" @size="lg" @checked={{true}} @label="Large" />
</template>
