import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';

export default class ToastStickyExample extends Component {
  @service notifications;

  stickyId = null;

  @action
  start() {
    if (this.stickyId !== null) {
      return;
    }
    this.stickyId = this.notifications.add('Syncing contacts...', 'info', 0);
  }

  @action
  finish() {
    if (this.stickyId === null) {
      return;
    }
    this.notifications.remove(this.stickyId);
    this.stickyId = null;
  }

  <template>
    <Button @size="sm" @text="Start sync toast" @onClick={{this.start}} />
    <Button @size="sm" @text="Finish sync" @onClick={{this.finish}} />
  </template>
}
