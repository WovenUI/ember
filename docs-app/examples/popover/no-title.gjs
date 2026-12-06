import Popover from '@wovenui/ember/components/popover';
import Button from '@wovenui/ember/components/button';
import Text from '@wovenui/ember/components/text';

<template>
  <Popover>
    <:trigger as |toggle isOpen|>
      <Button @text="No title" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="No title. Escape and outside click close it." />
    </:body>
  </Popover>
</template>
