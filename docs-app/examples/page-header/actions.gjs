import PageHeader from '@wovenui/ember/components/page-header';
import Button from '@wovenui/ember/components/button';

<template>
  <PageHeader @title="Riverside Tower">
    <:actions>
      <Button @size="sm" @text="Export" />
      <Button @variant="brand" @size="sm" @text="Add unit" />
    </:actions>
  </PageHeader>
</template>
