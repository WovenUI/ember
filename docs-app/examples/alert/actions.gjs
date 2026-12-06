import Alert from '@wovenui/ember/components/alert';
import Button from '@wovenui/ember/components/button';

<template>
  <Alert
    @variant="warning"
    @title="Check bounced"
    @description="Post-dated check #4821 was returned by the bank."
  >
    <:actions>
      <Button @size="sm" @text="Contact tenant" />
      <Button @variant="ghost" @size="sm" @text="Dismiss" />
    </:actions>
  </Alert>
</template>
