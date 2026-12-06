import Breadcrumb from '@wovenui/ember/components/breadcrumb';

const items = [
  { label: 'Breadcrumb', href: '#overview' },
  { label: 'Styles', href: '#styles' },
  { label: 'Slash separator' },
];

<template>
  <Breadcrumb @items={{items}} @separator="slash" />
</template>
