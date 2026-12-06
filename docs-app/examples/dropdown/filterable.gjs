import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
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

export default class FilterableExample extends Component {
  @tracked value;

  @action
  select(value) {
    this.value = value;
  }

  @action
  clear() {
    this.value = undefined;
  }

  <template>
    <Dropdown
      @filterable={{true}}
      @options={{areaOptions}}
      @value={{this.value}}
      @placeholder="Type to filter areas"
      @onSelect={{this.select}}
      @onClear={{this.clear}}
    />
  </template>
}
