import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Checkbox from '@wovenui/ember/components/checkbox';

export default class ControlledExample extends Component {
  @tracked checked = true;

  @action
  update(value) {
    this.checked = value;
  }

  <template>
    <Checkbox @checked={{this.checked}} @label="Include archived units" @onChange={{this.update}} />
    <span class="wu-text sm muted">Checked: {{this.checked}}</span>
  </template>
}
