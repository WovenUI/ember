import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Toggle from '@wovenui/ember/components/toggle';

export default class ToggleExample extends Component {
  @tracked on = true;

  @action
  update(value) {
    this.on = value;
  }

  <template>
    <Toggle @checked={{this.on}} @onChange={{this.update}} aria-label="Email alerts" />
    <span class="wu-text sm muted">On: {{this.on}}</span>
  </template>
}
