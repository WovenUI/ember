import Avatar from '@wovenui/ember/components/avatar';
import Topbar from '@wovenui/ember/components/topbar';

<template>
  <Topbar @brand="Acme">
    <:user>
      <Avatar @initials="JD" @size="sm" />
      <span class="wu-text sm">Jane Doe</span>
    </:user>
  </Topbar>
</template>
