import Toolbar from '@wovenui/ember/components/toolbar';
import Input from '@wovenui/ember/components/input';
import Button from '@wovenui/ember/components/button';

<template>
  <Toolbar @bordered={{true}} @size="sm">
    <Input
      @size="sm"
      @prefixIcon="⌕"
      @placeholder="Search units"
      aria-label="Search units"
    />
    <div class="wu-toolbar-end">
      <Button @size="sm" @icon="funnel" @text="Filters" />
    </div>
  </Toolbar>
</template>
