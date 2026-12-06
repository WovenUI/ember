import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';
import Text from '@wovenui/ember/components/text';

export default class NoEscExample extends Component {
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
    <Button @text="Open, Escape locked" @onClick={{this.show}} />
    <Modal @open={{this.open}} @title="Escape ignored" @closeOnEsc={{false}} @onClose={{this.close}}>
      <:body>
        <Text @text="Press Escape: nothing happens. The X, the backdrop and Done still close it." />
      </:body>
      <:footer>
        <Button @text="Done" @onClick={{this.close}} />
      </:footer>
    </Modal>
  </template>
}
