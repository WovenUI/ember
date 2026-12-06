import Breadcrumb from '@wovenui/ember/components/breadcrumb';

const items = [
  { label: 'Components', route: 'woven.index' },
  { label: 'Page header', route: 'woven.page-header' },
];

<template>
  <Breadcrumb @items={{items}} @compact={{true}} @parentsOnly={{true}} />
</template>
