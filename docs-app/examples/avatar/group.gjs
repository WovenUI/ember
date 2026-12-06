import Avatar from '@wovenui/ember/components/avatar';
import AvatarGroup from '@wovenui/ember/components/avatar-group';

<template>
  <AvatarGroup>
    <Avatar @initials="AM" />
    <Avatar @initials="SQ" />
    <Avatar @initials="ON" />
    <Avatar @src="https://i.pravatar.cc/100?img=12" @alt="Nina Petrova" />
  </AvatarGroup>
</template>
