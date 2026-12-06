import ProgressCircle from '@wovenui/ember/components/progress-circle';

<template>
  <ProgressCircle @value={{45}} @size="sm" @showText={{true}} aria-label="Small" />
  <ProgressCircle @value={{75}} @showText={{true}} aria-label="Default" />
  <ProgressCircle @value={{90}} @size="lg" @showText={{true}} aria-label="Large" />
</template>
