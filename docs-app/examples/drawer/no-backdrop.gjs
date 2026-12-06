import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Drawer from '@wovenui/ember/components/drawer';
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
    <Drawer @open={{this.open}} @title="Backdrop click ignored" @placement="end" @size="sm" @closeOnBackdrop={{false}} @onClose={{this.close}}>
      <:body><Text @text="Click outside: nothing happens. Escape or the X still close it." /></:body>
      <:footer><Button @text="Close" @onClick={{this.close}} /></:footer>
    </Drawer>
  </template>
}
