import Breadcrumb from '@wovenui/ember/components/breadcrumb';

const items = [
  { label: 'Breadcrumb', href: '#overview' },
  { label: 'Items', href: '#items' },
  { label: 'Links' },
];

<template>
  <Breadcrumb @items={{items}} />
</template>
