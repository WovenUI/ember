import PageHeader from '@wovenui/ember/components/page-header';
import Tag from '@wovenui/ember/components/tag';

<template>
  <PageHeader @title="Riverside Tower" @subtitle="42 units, South Congress">
    <:meta>
      <Tag @variant="success" @text="Active" />
      <span>Occupancy 91%</span>
    </:meta>
  </PageHeader>
</template>
