import Stat from '@wovenui/ember/components/stat';

<template>
  <div class="flex wrap gap-8">
    <Stat @label="Occupied units" @value="184" @delta="+4 this month" />
    <Stat @variant="success" @label="Occupied units" @value="184" @delta="+4 this month" />
    <Stat @variant="danger" @label="Occupied units" @value="184" @delta="+4 this month" />
  </div>
</template>
