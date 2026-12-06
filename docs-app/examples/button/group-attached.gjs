import Button from '@wovenui/ember/components/button';
import BtnGroup from '@wovenui/ember/components/btn-group';

<template>
  <BtnGroup @attached={{true}}>
    <Button @text="Day" />
    <Button @active={{true}} @text="Week" />
    <Button @text="Month" />
  </BtnGroup>
</template>
