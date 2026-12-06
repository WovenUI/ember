import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

export default class UncontrolledExample extends Component {
  @tracked picked = 'none yet';

  @action
  notePick(value) {
    this.picked = value;
  }

  <template>
    <Dropdown @options={{propertyTypeOptions}} @placeholder="Pick a type" @ariaLabel="Property type" @onSelect={{this.notePick}} />
    <span class="wu-text sm muted">Picked: {{this.picked}}</span>
  </template>
}
