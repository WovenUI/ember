import InputGroup from '@wovenui/ember/components/input-group';
import Input from '@wovenui/ember/components/input';

<template>
  <InputGroup @append="USD / month">
    <Input @placeholder="0" aria-label="Monthly rent" />
  </InputGroup>
</template>
