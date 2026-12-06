import DescList from '@wovenui/ember/components/desc-list';

const lease = [
  { term: 'Tenant', description: 'Carlos Rivera' },
  { term: 'Unit', description: 'Riverside Tower, 1204' },
  { term: 'Monthly rent', description: '$8,500' },
  { term: 'Lease ends', description: 'Dec 31, 2026' },
];

<template>
  <DescList @items={{lease}} @horizontal={{true}} />
</template>
