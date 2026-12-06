import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';

export default class LiveExample extends Component {
  @tracked clicks = 0;

  @action
  bump() {
    this.clicks += 1;
  }

  <template>
    <Button @text="Click while hovering" @onClick={{this.bump}} data-tooltip="Clicked {{this.clicks}} times" />
  </template>
}
