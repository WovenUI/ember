import Toolbar from '@wovenui/ember/components/toolbar';
import Button from '@wovenui/ember/components/button';

<template>
  <Toolbar>
    <div class="wu-toolbar-group">
      <Button @size="sm" @text="All units" />
      <Button @variant="ghost" @size="sm" @text="Occupied" />
    </div>
    <div class="wu-toolbar-end">
      <Button @variant="brand" @size="sm" @text="Add unit" />
    </div>
  </Toolbar>
</template>
