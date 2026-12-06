import Button from '@wovenui/ember/components/button';

<template>
  <Button @variant="brand" @subtle={{true}} @text="Approve" />
  <Button @variant="danger" @subtle={{true}} @icon="trash" @text="Delete" />
</template>
