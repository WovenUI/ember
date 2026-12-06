import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';

export default class BasicExample extends Component {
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
    <Button @text="Default" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Publish listing?"
      @message="Unit 1204 will become visible on all connected portals."
      @confirmText="Publish"
      @onClose={{this.close}}
      @onConfirm={{this.close}}
    />
  </template>
}
