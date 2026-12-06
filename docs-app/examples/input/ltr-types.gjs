import Input from '@wovenui/ember/components/input';

<template>
  <Input @type="tel" @inputmode="tel" @placeholder="+1 512 555 0134" aria-label="Phone" />
  <Input @type="number" @placeholder="2400" aria-label="Monthly rent" />
  <Input @type="email" @placeholder="name@example.com" aria-label="Email" />
  <Input @type="url" @placeholder="https://example.com" aria-label="Website" />
</template>
