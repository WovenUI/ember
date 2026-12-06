import Badge from '@wovenui/ember/components/badge';
import Button from '@wovenui/ember/components/button';

<template>
  <Badge @variant="danger" @value={{7}} @hidden={{true}}>
    <Button @icon="chat-circle" @shape="square" aria-label="Chats" />
  </Badge>
</template>
