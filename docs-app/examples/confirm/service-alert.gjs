import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';

export default class ServiceAlertExample extends Component {
  @service dialogs;

  @action
  tell() {
    return this.dialogs.alert({
      title: 'Export ready',
      message: 'The CSV has been sent to your email.',
    });
  }

  <template>
    <Button @text="Alert" @onClick={{this.tell}} />
  </template>
}
