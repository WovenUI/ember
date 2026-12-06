import ProgressCircle from '@wovenui/ember/components/progress-circle';

<template>
  <ProgressCircle @value={{60}} @showText={{true}} aria-label="Upload" />
  <ProgressCircle @value={{100}} @variant="success" @showText={{true}} aria-label="Rent collected" />
  <ProgressCircle @value={{80}} @variant="warning" @showText={{true}} aria-label="Storage quota" />
  <ProgressCircle @value={{95}} @variant="danger" @showText={{true}} aria-label="Seat limit" />
  <ProgressCircle @value={{45}} @variant="info" @showText={{true}} aria-label="Occupancy" />
</template>
