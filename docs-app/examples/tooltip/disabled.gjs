import Button from '@wovenui/ember/components/button';

<template>
  <span data-tooltip="Disabled button, wrapped so hover still registers" data-tooltip-position="bottom">
    <Button @text="Disabled" @disabled={{true}} />
  </span>
</template>
