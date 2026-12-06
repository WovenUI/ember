import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';

export default class ServiceExample extends Component {
  @service dialogs;

  @tracked result = 'none yet';

  @action
  async ask() {
    const confirmed = await this.dialogs.confirm({
      title: 'Archive unit?',
      message: 'Unit 1204 will leave the active list.',
      confirmText: 'Archive',
    });
    this.result = confirmed ? 'confirmed' : 'canceled';
  }

  <template>
    <Button @text="Confirm" @onClick={{this.ask}} />
    <span class="wu-text sm muted">Result: {{this.result}}</span>
  </template>
}
