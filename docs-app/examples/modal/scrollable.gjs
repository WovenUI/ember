import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';

export default class ScrollableExample extends Component {
  @tracked open = false;

  rows = ['brand', 'success', 'warning', 'danger', 'info'];

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    this.open = false;
  }

  <template>
    <Button @text="Open scrollable" @onClick={{this.show}} />
    <Modal @open={{this.open}} @title="Scrollable body" @size="sm" @onClose={{this.close}}>
      <:body>
        {{#each this.rows as |row|}}
          <p>Row for {{row}}.</p>
          <p>Second row for {{row}}.</p>
          <p>Third row for {{row}}.</p>
        {{/each}}
      </:body>
      <:footer>
        <Button @text="Close" @onClick={{this.close}} />
      </:footer>
    </Modal>
  </template>
}
