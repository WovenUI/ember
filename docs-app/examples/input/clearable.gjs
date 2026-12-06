import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Input from '@wovenui/ember/components/input';

export default class ClearableExample extends Component {
  @tracked value = 'Clear me';

  @action
  update(value) {
    this.value = value;
  }

  <template>
    <Input
      @value={{this.value}}
      @clearable={{true}}
      @onInput={{this.update}}
      aria-label="Search"
    />
  </template>
}
