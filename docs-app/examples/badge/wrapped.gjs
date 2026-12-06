import Badge from '@wovenui/ember/components/badge';
import Button from '@wovenui/ember/components/button';

<template>
  <Badge @variant="danger" @value={{5}}>
    <Button @icon="envelope" @shape="square" aria-label="Messages" />
  </Badge>
</template>
