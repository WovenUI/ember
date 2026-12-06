import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import InputGroup from '@wovenui/ember/components/input-group';
import Input from '@wovenui/ember/components/input';

export default class GroupBothExample extends Component {
  @tracked amount = '8500';

  @action
  update(value) {
    this.amount = value;
  }

  <template>
    <InputGroup @prepend="$" @append=".00">
      <Input @value={{this.amount}} @onInput={{this.update}} aria-label="Amount" />
    </InputGroup>
  </template>
}
