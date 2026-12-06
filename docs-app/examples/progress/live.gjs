import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Progress from '@wovenui/ember/components/progress';

export default class LiveExample extends Component {
  @tracked value = 62;

  @action
  bump() {
    this.value = this.value >= 100 ? 0 : this.value + 10;
  }

  <template>
    <Progress @value={{this.value}} @showText={{true}} aria-label="Upload" />
    <div>
      <Button
        @size="sm"
        @text="Bump progress"
        @onClick={{this.bump}}
        data-tooltip="Now at {{this.value}}%"
        data-test-woven-bump-progress
      />
    </div>
  </template>
}
