import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import ConfirmModal from '@wovenui/ember/components/confirm-modal';

export default class SubtitleExample extends Component {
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
    <Button @text="Subject line" @onClick={{this.show}} />
    <ConfirmModal
      @open={{this.open}}
      @title="Renew lease?"
      @subtitle="Unit 1204, Riverside Tower"
      @message="A new 12-month term starts on Jan 1, 2027."
      @confirmText="Renew"
      @onClose={{this.close}}
      @onConfirm={{this.close}}
    />
  </template>
}
