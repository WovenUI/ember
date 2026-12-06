import Card from '@wovenui/ember/components/card';
import InfoRow from '@wovenui/ember/components/info-row';
import Badge from '@wovenui/ember/components/badge';

<template>
  <Card @title="Lease">
    <InfoRow @label="Lease ends">
      <Badge @variant="warning" @text="42 days left" />
    </InfoRow>
  </Card>
</template>
