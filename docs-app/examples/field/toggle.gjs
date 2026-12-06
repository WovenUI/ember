import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Field from '@wovenui/ember/components/field';
import Toggle from '@wovenui/ember/components/toggle';

export default class ToggleExample extends Component {
  @tracked notify = true;

  @action
  setNotify(value) {
    this.notify = value;
  }

  <template>
    <Field @label="Notify tenants" @horizontal={{true}}>
      <Toggle @checked={{this.notify}} @onChange={{this.setNotify}} />
    </Field>
  </template>
}
