import Card from '@wovenui/ember/components/card';
import InfoRow from '@wovenui/ember/components/info-row';

<template>
  <Card @title="Lease summary">
    <InfoRow @label="Tenant" @value="Carlos Rivera" />
    <InfoRow @label="Unit" @value="Riverside Tower, 204" />
    <InfoRow @label="Rent" @value="$8,500/mo" />
  </Card>
</template>
