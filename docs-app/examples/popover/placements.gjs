import Popover from '@wovenui/ember/components/popover';
import Button from '@wovenui/ember/components/button';
import Text from '@wovenui/ember/components/text';

<template>
  <Popover @title="Placement" @placement="top">
    <:trigger as |toggle isOpen|>
      <Button @text="top" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="Above the trigger." />
    </:body>
  </Popover>
  <Popover @title="Placement" @placement="bottom">
    <:trigger as |toggle isOpen|>
      <Button @text="bottom" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="Below the trigger." />
    </:body>
  </Popover>
  <Popover @title="Placement" @placement="start">
    <:trigger as |toggle isOpen|>
      <Button @text="start" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="On the inline-start side." />
    </:body>
  </Popover>
  <Popover @title="Placement" @placement="end">
    <:trigger as |toggle isOpen|>
      <Button @text="end" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="On the inline-end side." />
    </:body>
  </Popover>
  <Popover @placement="bottom" @align="end">
    <:trigger as |toggle isOpen|>
      <Button @icon="dots-three" @shape="square" @onClick={{toggle}} aria-label="More" aria-expanded={{if isOpen "true" "false"}} />
    </:trigger>
    <:body>
      <Text @size="sm" @text="Hangs from the trigger's end edge." />
    </:body>
  </Popover>
</template>
