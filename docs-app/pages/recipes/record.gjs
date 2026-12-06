import Alert from '@wovenui/ember/components/alert';
import Button from '@wovenui/ember/components/button';

<template>
  <Alert
    @variant="info"
    @title="Record {{@model.record}}"
    @description="A link cell opened the woven.recipes.record child route with this row's id. In an app this route renders the record's detail page."
    data-test-recipes-record
  >
    <:actions>
      <Button @route="woven.recipes" @size="sm" @text="Close" />
    </:actions>
  </Alert>
</template>
