import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Toggle from '@wovenui/ember/components/toggle';

export default class ToggleLabelExample extends Component {
  @tracked on = true;

  @action
  update(value) {
    this.on = value;
  }

  <template>
    <Toggle @checked={{this.on}} @onChange={{this.update}}>
      Auto-assign leads
    </Toggle>
  </template>
}
