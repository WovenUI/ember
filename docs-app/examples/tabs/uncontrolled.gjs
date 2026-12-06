import Tabs from '@wovenui/ember/components/tabs';
import Text from '@wovenui/ember/components/text';

const tabs = [
  { id: 'overview', label: 'Overview' },
  { id: 'lease', label: 'Lease' },
  { id: 'checks', label: 'Checks' },
];

<template>
  <Tabs @tabs={{tabs}} as |tabId|>
    <Text @text="Active: {{tabId}}" />
  </Tabs>
</template>
