import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';

export default class DangerExample extends Component {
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
    <Button @text="Danger" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Delete vendor?"
      @message="Delete Summit Maintenance Co.? This cannot be undone."
      @confirmText="Delete"
      @cancelText="Keep vendor"
      @confirmVariant="danger"
      @onClose={{this.close}}
      @onConfirm={{this.close}}
    />
  </template>
}
