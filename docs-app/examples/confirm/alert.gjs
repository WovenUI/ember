import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';

export default class AlertExample extends Component {
  @tracked open = false;

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    this.open = false;
  }

  <template>
    <Button @text="Alert" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Export ready"
      @message="The CSV has been sent to your email."
      @confirmText="OK"
      @showCancel={{false}}
      @onClose={{this.close}}
      @onConfirm={{this.close}}
    />
  </template>
}
