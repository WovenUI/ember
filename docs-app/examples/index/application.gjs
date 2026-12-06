// app/templates/application.gjs
import ToastRegion from '@wovenui/ember/components/toast-region';
import LayerHost from '@wovenui/ember/components/layer-host';
import TooltipHost from '@wovenui/ember/components/tooltip-host';
import DialogHost from '@wovenui/ember/components/dialog-host';

<template>
  {{outlet}}

  <ToastRegion />
  <LayerHost />
  <TooltipHost />
  <DialogHost />
</template>
