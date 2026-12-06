import Progress from '@wovenui/ember/components/progress';

<template>
  <Progress @value={{50}} @size="sm" aria-label="Small" />
  <Progress @value={{50}} aria-label="Default" />
  <Progress @value={{50}} @size="lg" aria-label="Large" />
</template>
