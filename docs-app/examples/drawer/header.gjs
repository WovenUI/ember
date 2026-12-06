import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Drawer from '@wovenui/ember/components/drawer';
import Tag from '@wovenui/ember/components/tag';
import Text from '@wovenui/ember/components/text';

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
    <Drawer @open={{this.open}} @placement="end" @size="sm" @onClose={{this.close}}>
      <:header as |titleId|>
        <h2 id={{titleId}} class="wu-drawer-title">Custom header</h2>
        <Tag @variant="info" @text="3 filters" />
      </:header>
      <:body><Text @text="The heading above carries the yielded id." /></:body>
      <:footer><Button @text="Close" @onClick={{this.close}} /></:footer>
    </Drawer>
  </template>
}
