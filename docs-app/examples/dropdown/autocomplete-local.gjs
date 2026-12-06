import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Autocomplete from '@wovenui/ember/components/autocomplete';

const buildings = [
  { id: '1', name: 'Riverside Tower' },
  { id: '2', name: 'Bay Square' },
  { id: '3', name: 'Sky Gardens' },
  { id: '4', name: 'Park Heights' },
];

export default class AutocompleteLocalExample extends Component {
  @tracked buildingId;
  @tracked buildingName = '';

  @action
  pick(record) {
    this.buildingId = record.id;
    this.buildingName = record.name;
  }

  @action
  clear() {
    this.buildingId = undefined;
    this.buildingName = '';
  }

  <template>
    <Autocomplete
      @options={{buildings}}
      @value={{this.buildingId}}
      @selectedName={{this.buildingName}}
      @placeholder="Search buildings"
      @onSelect={{this.pick}}
      @onClear={{this.clear}}
    />
  </template>
}
