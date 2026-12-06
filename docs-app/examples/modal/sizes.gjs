import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';

export default class SizesExample extends Component {
  @tracked openSize = null;

  sizes = ['sm', 'md', 'lg', 'full'];
  rows = ['brand', 'success', 'warning', 'danger', 'info'];

  @action
  show(size) {
    this.openSize = size;
  }

  @action
  close() {
    this.openSize = null;
  }

  <template>
    {{#each this.sizes as |size|}}
      <Button @text="Open {{size}}" @onClick={{fn this.show size}} />
    {{/each}}
    <Modal
      @open={{if this.openSize true false}}
      @title="Size: {{this.openSize}}"
      @size={{this.openSize}}
      @onClose={{this.close}}
    >
      <:body>
        {{#each this.rows as |row|}}
          <p>Row for {{row}}, repeated so a small panel overflows and scrolls.</p>
        {{/each}}
      </:body>
      <:footer>
        <Button @text="Close" @onClick={{this.close}} />
      </:footer>
    </Modal>
  </template>
}
