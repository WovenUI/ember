import InputGroup from '@wovenui/ember/components/input-group';
import Input from '@wovenui/ember/components/input';

<template>
  <InputGroup @prepend="https://">
    <Input @placeholder="your-domain.com" aria-label="Website domain" />
  </InputGroup>
</template>
