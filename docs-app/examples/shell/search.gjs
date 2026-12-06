import Button from '@wovenui/ember/components/button';
import Input from '@wovenui/ember/components/input';
import Topbar from '@wovenui/ember/components/topbar';

<template>
  <Topbar @brand="Acme">
    <:search>
      <Input @size="sm" @prefixIcon="⌕" @placeholder="Search" aria-label="Search" />
    </:search>
    <:actions>
      <Button @variant="ghost" @shape="square" @icon="bell" aria-label="Notifications" />
    </:actions>
  </Topbar>
</template>
