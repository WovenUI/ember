import Toolbar from '@wovenui/ember/components/toolbar';
import Button from '@wovenui/ember/components/button';

<template>
  <Toolbar @bordered={{true}}>
    <div class="wu-toolbar-group">
      <Button @size="sm" @text="All units" />
      <Button @variant="ghost" @size="sm" @text="Occupied" />
      <Button @variant="ghost" @size="sm" @text="Vacant" />
    </div>
    <span class="wu-toolbar-separator" aria-hidden="true"></span>
    <Button @variant="ghost" @size="sm" @text="Export" />
    <div class="wu-toolbar-end">
      <Button @variant="brand" @size="sm" @text="Add unit" />
    </div>
  </Toolbar>
</template>
