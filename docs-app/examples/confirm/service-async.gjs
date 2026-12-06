import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';
import { runTask } from 'ember-lifeline';

export default class ServiceAsyncExample extends Component {
  @service dialogs;

  // onConfirm stands in for a request; a rejection would keep the dialog open.
  @action
  ask() {
    return this.dialogs.confirm({
      title: 'Delete vendor?',
      message: 'Summit Maintenance Co. will be removed. The request takes a moment.',
      confirmText: 'Delete',
      confirmingText: 'Deleting...',
      confirmVariant: 'danger',
      onConfirm: () => new Promise((resolve) => runTask(this, resolve, 1200)),
    });
  }

  <template>
    <Button @text="Async confirm" @onClick={{this.ask}} />
  </template>
}
