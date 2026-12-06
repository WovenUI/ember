import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { runTask } from 'ember-lifeline';
import Autocomplete from '@wovenui/ember/components/autocomplete';

const tenants = [
  { id: 't1', name: 'Carlos Rivera' },
  { id: 't2', name: 'Mei Chen' },
  { id: 't3', name: 'Kwame Mensah' },
  { id: 't4', name: 'Lena Fischer' },
];

export default class AutocompleteRemoteExample extends Component {
  @tracked tenantId;
  @tracked tenantName = '';
  @tracked created = [];

  // Stands in for a network search over tenant records.
  @action
  search(term) {
    const needle = term.toLowerCase();
    const all = [...tenants, ...this.created];
    return new Promise((resolve) => {
      runTask(this, () => resolve(all.filter((tenant) => tenant.name.toLowerCase().includes(needle))), 400);
    });
  }

  @action
  create(term) {
    const record = { id: `new-${this.created.length + 1}`, name: term };
    this.created = [...this.created, record];
    return record;
  }

  @action
  pick(record) {
    this.tenantId = record.id;
    this.tenantName = record.name;
  }

  @action
  clear() {
    this.tenantId = undefined;
    this.tenantName = '';
  }

  <template>
    <Autocomplete
      @value={{this.tenantId}}
      @selectedName={{this.tenantName}}
      @placeholder="Search tenants"
      @onSearch={{this.search}}
      @onCreate={{this.create}}
      @onSelect={{this.pick}}
      @onClear={{this.clear}}
    />
    <span class="wu-text sm muted">Selected: {{if this.tenantName this.tenantName "none"}}</span>
  </template>
}
