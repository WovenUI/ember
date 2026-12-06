import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { runTask } from 'ember-lifeline';
import Dropdown from '@wovenui/ember/components/dropdown';

const areaOptions = [
  { value: 'south-congress', label: 'South Congress', group: 'Austin' },
  { value: 'downtown', label: 'Downtown Austin', group: 'Austin' },
  { value: 'zilker', label: 'Zilker', group: 'Austin' },
  { value: 'mueller', label: 'Mueller', group: 'Austin' },
  { value: 'the-domain', label: 'The Domain', group: 'Austin' },
  { value: 'bondi', label: 'Bondi Beach', group: 'Sydney' },
  { value: 'surry-hills', label: 'Surry Hills', group: 'Sydney' },
  { value: 'the-rocks', label: 'The Rocks', group: 'Sydney' },
  { value: 'newtown', label: 'Newtown', group: 'Sydney' },
  { value: 'shoreditch', label: 'Shoreditch', group: 'London' },
];

export default class RemoteExample extends Component {
  @tracked value;
  @tracked label = '';

  // Stands in for a network search: resolves a filtered slice after a short delay.
  @action
  search(term) {
    const needle = term.toLowerCase();
    return new Promise((resolve) => {
      runTask(this, () => resolve(areaOptions.filter((area) => area.label.toLowerCase().includes(needle))), 400);
    });
  }

  @action
  select(value, option) {
    this.value = value;
    this.label = option.label;
  }

  @action
  clear() {
    this.value = undefined;
    this.label = '';
  }

  <template>
    <Dropdown
      @filterable={{true}}
      @remote={{true}}
      @minChars={{2}}
      @searchDebounce={{250}}
      @promptText="Type two letters"
      @emptyText="No areas match"
      @value={{this.value}}
      @selectedLabel={{this.label}}
      @placeholder="Search areas (remote)"
      @onSearch={{this.search}}
      @onSelect={{this.select}}
      @onClear={{this.clear}}
    />
  </template>
}
