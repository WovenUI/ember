import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq } from 'ember-truth-helpers';
import DataTable from '@wovenui/ember/components/data-table';

const OWNERS = [
  { id: 'o1', displayName: 'Ana Souza' },
  { id: 'o2', displayName: 'Daniel Okafor' },
  { id: 'o3', displayName: 'Mei Lin' },
  { id: 'o4', displayName: 'Priya Nair' },
];

const COMPANIES = ['Summit Properties', 'Crestline', 'Ironwood', 'Bluegate Realty'];

export default class EditingExample extends Component {
  @tracked lastEdit = 'none yet';

  @tracked rows = [
    { id: 'e-1', displayName: 'Riverside Tower', units: 42, companyName: 'Summit Properties', owner: { displayName: 'Carlos Rivera' } },
    { id: 'e-2', displayName: 'City Views', units: 18, companyName: 'Crestline', owner: '' },
    { id: 'e-3', displayName: 'Maple Residence', units: 60, companyName: 'Ironwood', owner: { displayName: 'Sofia Rossi' } },
  ];

  columns = [
    { name: 'Name', valuePath: 'displayName', width: 200, editable: 'text' },
    { name: 'Units', valuePath: 'units', width: 100, editable: 'number', numeric: true },
    { name: 'Company', valuePath: 'companyName', width: 200, editable: 'select', options: COMPANIES },
    { name: 'Owner', valuePath: 'owner', width: 220, editable: 'search', onSearch: (term) => this.searchOwners(term), labelKey: 'displayName' },
  ];

  // No backend here: the search resolves from a local list.
  async searchOwners(term) {
    const needle = String(term ?? '').toLowerCase();
    return OWNERS.filter((o) => o.displayName.toLowerCase().includes(needle));
  }

  // value is a string, a number (or null), an option value, or the picked record.
  @action
  saveCell(row, key, value) {
    this.rows = this.rows.map((item) => (item.id === row.id ? { ...item, [key]: value } : item));
    const shown = value && typeof value === 'object' ? value.displayName : value;
    this.lastEdit = `${row.displayName}.${key} = ${shown ?? 'null'}`;
  }

  <template>
    <DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.saveCell}} as |cell|>
      {{#if (eq cell.key "owner")}}
        {{if cell.value.displayName cell.value.displayName cell.value}}
      {{else}}
        {{cell.value}}
      {{/if}}
    </DataTable>
    <span class="wu-text sm muted">Last edit: {{this.lastEdit}}</span>
  </template>
}
