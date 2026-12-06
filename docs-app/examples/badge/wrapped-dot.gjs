import Badge from '@wovenui/ember/components/badge';
import Button from '@wovenui/ember/components/button';

<template>
  <Badge @variant="success" @isDot={{true}}>
    <Button @icon="bell" @shape="square" aria-label="Notifications" />
  </Badge>
</template>
