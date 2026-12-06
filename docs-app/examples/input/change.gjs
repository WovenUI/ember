import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Input from '@wovenui/ember/components/input';

export default class ChangeExample extends Component {
  @tracked changes = 0;

  @action
  count() {
    this.changes += 1;
  }

  <template>
    <Input
      @placeholder="Type, then blur or press Enter"
      @onChange={{this.count}}
      aria-label="Unit reference"
    />
    <span class="wu-text sm muted">Changes: {{this.changes}}</span>
  </template>
}
