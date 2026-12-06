import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';
import { or } from 'ember-truth-helpers';

export default class ReserveSpaceExample extends Component {
  @tracked checkNumber = '';
  @tracked checkError = null;

  @action
  setCheckNumber(value) {
    this.checkNumber = value;
    this.checkError =
      value && !/^[0-9]{6}$/.test(value)
        ? 'Enter the six digits printed on the check'
        : null;
  }

  <template>
    <Field @label="Check number" @status={{if this.checkError "error"}} @hint={{or this.checkError "Six digits"}} @required={{true}}>
      <Input
        @value={{this.checkNumber}}
        @inputmode="numeric"
        @onInput={{this.setCheckNumber}}
        pattern="[0-9]*"
      />
    </Field>
  </template>
}
