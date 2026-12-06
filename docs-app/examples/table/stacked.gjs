import { eq } from 'ember-truth-helpers';
import Button from '@wovenui/ember/components/button';
import DataTable from '@wovenui/ember/components/data-table';
import CellText from '@wovenui/ember/components/cell/text';
import CellTag from '@wovenui/ember/components/cell/tag';
import CellNumber from '@wovenui/ember/components/cell/number';

const COLUMNS = [
  { name: 'Name', valuePath: 'name', width: 200, cell: CellText, stackedLabel: false },
  { name: 'Role', valuePath: 'role', width: 120, cell: CellTag, cellArgs: { variant: 'info' } },
  { name: 'Email', valuePath: 'email', width: 220, cell: CellText },
  { name: 'Units', valuePath: 'units', width: 90, numeric: true, cell: CellNumber },
  { name: 'Actions', valuePath: 'id', width: 100, isSortable: false, isResizable: false },
];

const ROWS = [
  { id: 'c-1', name: 'Carlos Rivera', role: 'owner', email: 'carlos@example.com', units: 3 },
  { id: 'c-2', name: 'Aiko Tanaka', role: 'tenant', email: 'aiko@example.com', units: 1 },
  { id: 'c-3', name: 'Omar Haddad', role: 'lead', email: null, units: 0 },
];

<template>
  <DataTable @columns={{COLUMNS}} @rows={{ROWS}} @stacked={{true}} as |cell|>
    {{#if (eq cell.key "id")}}
      <div class="wu-table-actions">
        <Button @size="sm" @text="Open" aria-label="Open {{cell.row.name}}" />
      </div>
    {{/if}}
  </DataTable>
</template>
