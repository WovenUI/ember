import Button from '@wovenui/ember/components/button';
import EmptyState from '@wovenui/ember/components/empty-state';

<template>
  <EmptyState
    @icon="🏢"
    @title="No properties yet"
    @description="Add your first property to start tracking units, tenants, and leases."
  >
    <:actions>
      <Button @variant="brand" @size="sm" @text="Add Property" />
    </:actions>
  </EmptyState>
</template>
