import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq } from '@ember/helper';
import FieldGroup from '@wovenui/ember/components/field-group';
import Radio from '@wovenui/ember/components/radio';

export default class FieldGroupExample extends Component {
  @tracked paymentMethod = null;

  @action
  setPaymentMethod(value) {
    this.paymentMethod = value;
  }

  <template>
    <FieldGroup
      @label="Payment method"
      @required={{true}}
      @status={{if this.paymentMethod null "error"}}
      @hint={{if this.paymentMethod null "Choose how the tenant pays"}}
    >
      <div class="wu-check-group">
        <Radio
          @name="woven-pay"
          @value="check"
          @label="Check"
          @checked={{eq this.paymentMethod "check"}}
          @onChange={{this.setPaymentMethod}}
        />
        <Radio
          @name="woven-pay"
          @value="transfer"
          @label="Bank transfer"
          @checked={{eq this.paymentMethod "transfer"}}
          @onChange={{this.setPaymentMethod}}
        />
      </div>
    </FieldGroup>
  </template>
}
