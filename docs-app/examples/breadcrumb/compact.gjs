import Breadcrumb from '@wovenui/ember/components/breadcrumb';

const items = [
  { label: 'Breadcrumb', href: '#overview' },
  { label: 'Styles', href: '#styles' },
  { label: 'Compact' },
];

<template>
  <Breadcrumb @items={{items}} @compact={{true}} />
</template>
