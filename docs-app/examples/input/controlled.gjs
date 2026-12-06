import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Input from '@wovenui/ember/components/input';

export default class ControlledExample extends Component {
  @tracked value = 'Riverside Tower';

  @action
  update(value) {
    this.value = value;
  }

  <template>
    <Input
      @value={{this.value}}
      @placeholder="Property name"
      @onInput={{this.update}}
      aria-label="Property name"
    />
    <span class="wu-text sm muted">Value: {{this.value}}</span>
  </template>
}
