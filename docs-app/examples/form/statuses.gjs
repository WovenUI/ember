import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';

<template>
  <div class="flex col gap-1">
    <Field @label="Monthly rent" @status="error" @hint="Enter a rent greater than 0">
      <Input @value="-100" />
    </Field>
    <Field @label="Monthly rent" @status="warning" @hint="Above the area average; check the amount">
      <Input @value="400000" />
    </Field>
    <Field @label="Monthly rent" @status="success" @hint="Matches the signed lease">
      <Input @value="85000" />
    </Field>
    <Field @label="Monthly rent" @hint="In US dollars">
      <Input @value="85000" />
    </Field>
    <Field @label="Monthly rent">
      <Input @value="85000" />
    </Field>
  </div>
</template>
