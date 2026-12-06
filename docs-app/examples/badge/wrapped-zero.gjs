import Badge from '@wovenui/ember/components/badge';
import Button from '@wovenui/ember/components/button';

<template>
  <Badge @variant="brand" @value={{0}}>
    <Button @icon="star" @shape="square" aria-label="Favorites" />
  </Badge>
</template>
