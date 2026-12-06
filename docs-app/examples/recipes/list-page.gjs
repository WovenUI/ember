import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq, fn, not } from '@ember/helper';
import ListPage from '@wovenui/ember/components/list-page';
import DataTable from '@wovenui/ember/components/data-table';
import Button from '@wovenui/ember/components/button';
import Tabs from '@wovenui/ember/components/tabs';
import Segmented from '@wovenui/ember/components/segmented';
import Input from '@wovenui/ember/components/input';
import Dropdown from '@wovenui/ember/components/dropdown';
import EmptyState from '@wovenui/ember/components/empty-state';
import { columns } from './columns.gjs';

const LEASES = [
  { id: '1', reference: 'L-1001', tenant: 'Jane Doe', unit: 'Unit 101', typeLabel: 'Residential', status: 'ACTIVE', rent: 8500000, currency: 'USD', area: 1250, startDate: '2026-01-15' },
  { id: '2', reference: 'L-1002', tenant: 'Omar Haddad', unit: 'Unit 102', typeLabel: 'Residential', status: 'DRAFT', rent: 7200000, currency: 'USD', area: 980, startDate: '2026-02-01' },
  { id: '3', reference: 'L-1003', tenant: 'Acme LLC', unit: 'Shop 3', typeLabel: 'Commercial', status: 'ACTIVE', rent: 24000000, currency: 'USD', area: 2400, startDate: '2025-11-01' },
  { id: '4', reference: 'L-1004', tenant: null, unit: 'Unit 204', typeLabel: 'Residential', status: 'EXPIRED', rent: 6400000, currency: 'USD', area: 860, startDate: '2025-03-10' },
  { id: '5', reference: 'L-1005', tenant: 'Mei Chen', unit: '', typeLabel: 'Residential', status: 'RENEWED', rent: 9100000, currency: 'USD', area: 1310, startDate: '2026-04-01' },
  { id: '6', reference: 'L-1006', tenant: 'Lucas Silva', unit: 'Office 7', typeLabel: 'Commercial', status: 'TERMINATED', rent: 15500000, currency: 'SAR', area: null, startDate: '2025-06-20' },
  { id: '7', reference: 'L-1007', tenant: 'Priya Nair', unit: 'Unit 305', typeLabel: null, status: 'ACTIVE', rent: null, currency: 'USD', area: 1100, startDate: null },
  { id: '8', reference: 'L-1008', tenant: 'Daniel Kim', unit: 'Unit 306', typeLabel: 'Residential', status: null, rent: 8800000, currency: 'USD', area: 1180, startDate: '2026-07-01' },
  { id: '9', reference: 'L-1009', tenant: 'Globex Holdings', unit: 'Shop 9', typeLabel: 'Commercial', status: 'ACTIVE', rent: 31000000, currency: 'USD', area: 3050, startDate: '2026-09-15' },
  { id: '10', reference: 'L-1010', tenant: 'Sofia Rossi', unit: 'Unit 410', typeLabel: 'Residential', status: 'DRAFT', rent: 7600000, currency: 'USD', area: 1020, startDate: '2026-11-01' },
];

const ROW_STATES = [
  { id: 'unfiltered', label: 'Unfiltered' },
  { id: 'filtered', label: 'Filtered' },
  { id: 'filtered-equal', label: 'Filtered, equal' },
  { id: 'empty', label: 'Empty' },
];

const TABS = [
  { id: 'all', label: 'All', count: 10 },
  { id: 'mine', label: 'Mine', count: 4 },
  { id: 'archived', label: 'Archived', count: 0 },
];

const STATUS_OPTIONS = [
  { id: 'all', label: 'All', count: 10 },
  { id: 'active', label: 'Active', count: 4 },
  { id: 'draft', label: 'Draft', count: 2 },
];

const SORT_OPTIONS = [
  { value: 'newest', label: 'Newest first' },
  { value: 'oldest', label: 'Oldest first' },
  { value: 'rent', label: 'Highest rent' },
];

const ROW_ACTIONS = [
  { key: 'view', label: 'View', icon: 'file-text', onSelect: () => {} },
  { key: 'history', label: 'History', icon: 'clock-counter-clockwise', onSelect: () => {} },
  { key: 'delete', label: 'Delete', icon: 'trash', variant: 'danger', onSelect: () => {} },
];

const runRowAction = (value, option) => option.onSelect?.();

export default class ListPageExample extends Component {
  @tracked rowState = 'unfiltered';
  @tracked activeTab = 'all';
  @tracked statusFilter = 'all';
  @tracked search = '';
  @tracked sort = 'newest';

  get rows() {
    if (this.rowState === 'empty') return [];
    if (this.rowState === 'filtered') return LEASES.slice(0, 4);
    return LEASES;
  }

  @action
  setRowState(state) {
    this.rowState = state;
  }

  @action
  setTab(id) {
    this.activeTab = id;
  }

  @action
  setStatusFilter(id) {
    this.statusFilter = id;
  }

  @action
  setSearch(value) {
    this.search = value;
  }

  @action
  setSort(value) {
    this.sort = value;
  }

  <template>
    <div class="flex x-center gap-2 wrap" role="group" aria-label="Row state">
      {{#each ROW_STATES as |state|}}
        <Button
          @size="xs"
          @variant={{if (eq this.rowState state.id) "brand"}}
          @text={{state.label}}
          @onClick={{fn this.setRowState state.id}}
          aria-pressed={{if (eq this.rowState state.id) "true" "false"}}
        />
      {{/each}}
    </div>

    <ListPage
      @title="Leases"
      @subtitle="Every lease in the active region."
      @isEmpty={{not this.rows.length}}
    >
      <:action>
        <Button @variant="brand" @icon="plus" @text="New lease" />
      </:action>

      <:switcher>
        <Tabs @tabs={{TABS}} @activeTab={{this.activeTab}} @onChange={{this.setTab}} />
      </:switcher>

      <:toolbar>
        <Segmented
          @options={{STATUS_OPTIONS}}
          @value={{this.statusFilter}}
          @onChange={{this.setStatusFilter}}
          @fit={{true}}
        />
        <div class="w-64">
          <Input
            @value={{this.search}}
            @onInput={{this.setSearch}}
            type="search"
            autocomplete="off"
            placeholder="Search reference, tenant..."
            aria-label="Search leases"
          />
        </div>
        <Button @variant="subtle" @text="Filters" />
      </:toolbar>

      <:toolbarEnd>
        <Dropdown
          @align="end"
          @options={{SORT_OPTIONS}}
          @value={{this.sort}}
          @onSelect={{this.setSort}}
        />
      </:toolbarEnd>

      <:body as |page|>
        <DataTable
          @columns={{columns}}
          @rows={{this.rows}}
          @pinColumns={{true}}
          @sortable={{true}}
          @showOptions={{true}}
          @optionsTarget={{page.optionsTarget}}
          @stacked={{true}}
          as |cell|
        >
          {{#if (eq cell.key "id")}}
            <div class="wu-table-actions">
              <Dropdown
                @options={{ROW_ACTIONS}}
                @onSelect={{runRowAction}}
                @searchable={{false}}
                @align="end"
              >
                <:trigger as |toggle isOpen|>
                  <Button
                    @icon="dots-three"
                    @shape="square"
                    @onClick={{toggle}}
                    aria-label="Actions for lease {{cell.row.reference}}"
                    aria-expanded={{if isOpen "true" "false"}}
                  />
                </:trigger>
              </Dropdown>
            </div>
          {{/if}}
        </DataTable>
      </:body>

      <:empty>
        <EmptyState @description="No leases yet." />
      </:empty>

      <:footer as |page|>
        <page.Pager @page={{1}} @limit={{50}} @total={{this.rows.length}} />
      </:footer>
    </ListPage>
  </template>
}
