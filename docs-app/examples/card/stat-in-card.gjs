import Card from '@wovenui/ember/components/card';
import Stat from '@wovenui/ember/components/stat';

<template>
  <Card>
    <Stat @variant="success" @label="Occupancy rate" @value="94%" @delta="+2.1% this month" />
  </Card>
</template>
