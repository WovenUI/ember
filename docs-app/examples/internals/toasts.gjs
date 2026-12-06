import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { fn } from '@ember/helper';
import Button from '@wovenui/ember/components/button';

const LABELS = { success: 'Success', info: 'Info', warning: 'Warning', error: 'Error' };

export default class ToastsExample extends Component {
  @service notifications;

  count = 0;

  @action
  fire(type) {
    this.count += 1;
    this.notifications[type](`${LABELS[type]} toast #${this.count}`);
  }

  <template>
    <Button @variant="subtle" @size="sm" @text="Fire success" @onClick={{fn this.fire "success"}} />
    <Button @variant="subtle" @size="sm" @text="Fire info" @onClick={{fn this.fire "info"}} />
    <Button @variant="subtle" @size="sm" @text="Fire warning" @onClick={{fn this.fire "warning"}} />
    <Button @variant="subtle" @size="sm" @text="Fire error" @onClick={{fn this.fire "error"}} />
  </template>
}
