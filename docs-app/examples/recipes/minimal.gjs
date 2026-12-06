import ListPage from '@wovenui/ember/components/list-page';
import DataTable from '@wovenui/ember/components/data-table';
import CellText from '@wovenui/ember/components/cell/text';
import CellPerson from '@wovenui/ember/components/cell/person';
import CellNumber from '@wovenui/ember/components/cell/number';

const columns = [
  { name: 'Vendor', valuePath: 'name', width: 220, cell: CellText },
  { name: 'Contact', valuePath: 'contact', width: 200, cell: CellPerson },
  { name: 'Open orders', valuePath: 'openOrders', width: 140, numeric: true, cell: CellNumber },
];

const vendors = [
  { id: 'v1', name: 'Acme Plumbing', contact: 'Jane Doe', openOrders: 3 },
  { id: 'v2', name: 'Initech Electrical', contact: null, openOrders: 0 },
  { id: 'v3', name: 'Globex Cooling', contact: 'Omar Haddad', openOrders: 12 },
];

<template>
  <ListPage @title="Vendors">
    <:body as |page|>
      <DataTable
        @columns={{columns}}
        @rows={{vendors}}
        @showOptions={{true}}
        @optionsTarget={{page.optionsTarget}}
        @stacked={{true}}
      />
    </:body>
  </ListPage>
</template>
