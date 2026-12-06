import Popover from '@wovenui/ember/components/popover';
import Button from '@wovenui/ember/components/button';
import Text from '@wovenui/ember/components/text';

<template>
  <Popover @title="Details">
    <:trigger as |toggle isOpen|>
      <Button @text="Open" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="The popover keeps its own open state." />
    </:body>
  </Popover>
</template>
