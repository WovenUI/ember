import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';
import Text from '@wovenui/ember/components/text';
import Tag from '@wovenui/ember/components/tag';

export default class HeaderExample extends Component {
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
    <Button @text="Open custom header" @onClick={{this.show}} />
    <Modal @open={{this.open}} @onClose={{this.close}}>
      <:header as |titleId|>
        <h2 id={{titleId}} class="wu-modal-title">Custom header</h2>
        <Tag @variant="warning" @text="Draft" />
      </:header>
      <:body><Text @text="The heading above carries the yielded id." /></:body>
      <:footer><Button @text="Close" @onClick={{this.close}} /></:footer>
    </Modal>
  </template>
}
