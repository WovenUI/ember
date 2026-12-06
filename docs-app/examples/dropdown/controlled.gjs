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

export default class ControlledExample extends Component {
  @tracked value = 'downtown';

  @action
  select(value) {
    this.value = value;
  }

  <template>
    <Dropdown
      @options={{areaOptions}}
      @value={{this.value}}
      @placeholder="Select an area"
      @ariaLabel="Area"
      @onSelect={{this.select}}
    />
    <span class="wu-text sm muted">Value: {{this.value}}</span>
  </template>
}
