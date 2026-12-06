import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import DataTable from '@wovenui/ember/components/data-table';
import Pagination from '@wovenui/ember/components/pagination';

const COLUMNS = [
  { name: 'Name', valuePath: 'displayName', width: 200 },
  { name: 'Role', valuePath: 'role', width: 120 },
  { name: 'Email', valuePath: 'email', width: 220 },
  { name: 'Company', valuePath: 'company.name', width: 180 },
  { name: 'Units', valuePath: 'units', width: 90, numeric: true },
];

const ROWS = [
  { id: 'c-1', displayName: 'Carlos Rivera', role: 'owner', email: 'carlos@example.com', phone: '+1 512 555 0111', company: { name: 'Summit Properties' }, units: 3, tags: ['owner', 'lead'] },
  { id: 'c-2', displayName: 'Aiko Tanaka', role: 'tenant', email: 'aiko@example.com', phone: '+65 6555 0222', company: { name: 'Crestline' }, units: 1, tags: ['tenant'] },
  { id: 'c-3', displayName: 'Omar Haddad', role: 'lead', email: 'omar@example.com', phone: '+44 20 7946 0333', company: { name: 'Ironwood' }, units: 0, tags: ['lead'] },
  { id: 'c-4', displayName: 'Sofia Rossi', role: 'owner', email: 'sofia@example.com', phone: '+61 2 5550 0444', company: { name: 'Bluegate Realty' }, units: 5, tags: ['owner'] },
];

export default class PagedExample extends Component {
  @tracked page = 1;
  @tracked limit = 50;

  total = 430;

  @action
  setPage(page) {
    this.page = page;
  }

  @action
  setLimit(limit) {
    this.limit = limit;
    this.page = 1;
  }

  <template>
    <DataTable
      @columns={{COLUMNS}}
      @rows={{ROWS}}
      @sortable={{true}}
      @showOptions={{true}}
      @tableId="docs-paged"
      as |cell|
    >
      {{cell.value}}
    </DataTable>
    <Pagination
      @page={{this.page}}
      @limit={{this.limit}}
      @total={{this.total}}
      @onPageChange={{this.setPage}}
      @onLimitChange={{this.setLimit}}
    />
  </template>
}
