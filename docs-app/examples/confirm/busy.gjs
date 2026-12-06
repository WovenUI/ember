import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';
import { runTask } from 'ember-lifeline';

export default class BusyExample extends Component {
  @tracked open = false;
  @tracked isConfirming = false;

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    if (this.isConfirming) return;
    this.open = false;
  }

  // Stands in for a request: the dialog stays busy until it settles.
  @action
  confirm() {
    if (this.isConfirming) return;
    this.isConfirming = true;
    runTask(
      this,
      () => {
        this.isConfirming = false;
        this.open = false;
      },
      1600,
    );
  }

  <template>
    <Button @text="Async confirm" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Regenerate API key?"
      @message="The current key stops working at once. Apps that use it will need the new key."
      @confirmText="Regenerate"
      @cancelText="Cancel"
      @confirmVariant="danger"
      @isConfirming={{this.isConfirming}}
      @confirmingText="Regenerating..."
      @onClose={{this.close}}
      @onConfirm={{this.confirm}}
    />
  </template>
}
