import Card from '@wovenui/ember/components/card';
import InfoRow from '@wovenui/ember/components/info-row';

<template>
  <Card @title="Annual charges">
    <InfoRow @label="Rent" @value="$120,000" />
    <InfoRow @label="Service fees" @value="$9,600" />
    <InfoRow @label="Total" @value="$129,600" class="total" />
  </Card>
</template>
