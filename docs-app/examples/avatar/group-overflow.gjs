import Avatar from '@wovenui/ember/components/avatar';
import AvatarGroup from '@wovenui/ember/components/avatar-group';

<template>
  <AvatarGroup role="group" aria-label="Assignees">
    <Avatar @initials="AM" @size="sm" />
    <Avatar @initials="SQ" @size="sm" />
    <Avatar @initials="+3" @size="sm" />
  </AvatarGroup>
</template>
