import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';
import Field from '@wovenui/ember/components/field';
import Textarea from '@wovenui/ember/components/textarea';

export default class BodyExample extends Component {
  @tracked open = false;
  @tracked reason = '';

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    this.open = false;
  }

  @action
  setReason(value) {
    this.reason = value;
  }

  <template>
    <Button @text="With body" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Delete contact?"
      @message="This cannot be undone."
      @confirmText="Delete"
      @confirmVariant="danger"
      @onClose={{this.close}}
      @onConfirm={{this.close}}
    >
      <Field @label="Reason" @required={{true}}>
        <Textarea @rows={{2}} @value={{this.reason}} @onInput={{this.setReason}} />
      </Field>
    </ConfirmModal>
  </template>
}
