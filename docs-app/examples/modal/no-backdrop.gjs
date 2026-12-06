import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';
import Text from '@wovenui/ember/components/text';

export default class NoBackdropExample extends Component {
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
    <Button @text="Open, backdrop locked" @onClick={{this.show}} />
    <Modal @open={{this.open}} @title="Backdrop click ignored" @closeOnBackdrop={{false}} @onClose={{this.close}}>
      <Text @text="Click outside: nothing happens. Escape or the X still close it." />
    </Modal>
  </template>
}
