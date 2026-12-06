import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Toggle from '@wovenui/ember/components/toggle';

export default class ToggleSizesExample extends Component {
  @tracked on = true;

  @action
  update(value) {
    this.on = value;
  }

  <template>
    <Toggle @checked={{this.on}} @size="sm" @onChange={{this.update}}>Small</Toggle>
    <Toggle @checked={{this.on}} @onChange={{this.update}}>Default</Toggle>
    <Toggle @checked={{this.on}} @size="lg" @onChange={{this.update}}>Large</Toggle>
  </template>
}
