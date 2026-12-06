import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';

export default class ToastClearExample extends Component {
  @service notifications;

  @action
  clear() {
    this.notifications.clear();
  }

  <template>
    <Button @variant="ghost" @size="sm" @text="Clear all" @onClick={{this.clear}} />
  </template>
}
