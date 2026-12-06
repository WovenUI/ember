import Popover from '@wovenui/ember/components/popover';
import Button from '@wovenui/ember/components/button';
import Text from '@wovenui/ember/components/text';

<template>
  <Popover @title="Confirm">
    <:trigger as |toggle isOpen|>
      <Button @text="With footer" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="Archive this unit?" />
    </:body>
    <:footer>
      <Button @text="Archive" @size="sm" @variant="danger" />
    </:footer>
  </Popover>
</template>
