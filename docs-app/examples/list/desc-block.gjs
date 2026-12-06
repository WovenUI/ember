import DescList from '@wovenui/ember/components/desc-list';
import Tag from '@wovenui/ember/components/tag';

<template>
  <DescList @horizontal={{true}} class="divided">
    <div>
      <dt>Status</dt>
      <dd><Tag @variant="success" @text="Active" /></dd>
    </div>
  </DescList>
</template>
