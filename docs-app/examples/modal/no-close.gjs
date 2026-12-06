import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';
import Text from '@wovenui/ember/components/text';

export default class NoCloseExample extends Component {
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
    <Button @text="Open without close button" @onClick={{this.show}} />
    <Modal @open={{this.open}} @title="No close button" @showClose={{false}} @onClose={{this.close}}>
      <:body><Text @text="Use the footer button, the backdrop or Escape." /></:body>
      <:footer><Button @text="Done" @onClick={{this.close}} /></:footer>
    </Modal>
  </template>
}
