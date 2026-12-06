import InputGroup from '@wovenui/ember/components/input-group';
import Input from '@wovenui/ember/components/input';

<template>
  <InputGroup @prepend="$">
    <Input @size="sm" @placeholder="Small" aria-label="Amount, small" />
  </InputGroup>
  <InputGroup @prepend="$">
    <Input @placeholder="Default" aria-label="Amount, default" />
  </InputGroup>
  <InputGroup @prepend="$">
    <Input @size="lg" @placeholder="Large" aria-label="Amount, large" />
  </InputGroup>
</template>
