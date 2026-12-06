import Input from '@wovenui/ember/components/input';

<template>
  <Input @size="sm" @placeholder="Small" aria-label="Search, small" />
  <Input @placeholder="Default" aria-label="Search, default" />
  <Input @size="lg" @placeholder="Large" aria-label="Search, large" />
</template>
