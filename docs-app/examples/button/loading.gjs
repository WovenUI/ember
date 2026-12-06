import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';

export default class LoadingExample extends Component {
  @tracked loading = false;

  @action
  toggle() {
    this.loading = !this.loading;
  }

  <template>
    <Button
      @variant="brand"
      @loading={{this.loading}}
      @text={{if this.loading "Saving" "Click to load"}}
      @onClick={{this.toggle}}
    />
  </template>
}
