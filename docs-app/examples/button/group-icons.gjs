import Button from '@wovenui/ember/components/button';
import BtnGroup from '@wovenui/ember/components/btn-group';

<template>
  <BtnGroup @attached={{true}}>
    <Button @shape="square" @icon="caret-left" aria-label="Previous" />
    <Button @shape="square" @icon="caret-right" aria-label="Next" />
  </BtnGroup>
</template>
