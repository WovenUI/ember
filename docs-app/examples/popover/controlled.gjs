import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Popover from '@wovenui/ember/components/popover';
import Button from '@wovenui/ember/components/button';
import Text from '@wovenui/ember/components/text';

export default class ControlledExample extends Component {
  @tracked open = false;

  @action
  setOpen(open) {
    this.open = open;
  }

  @action
  close() {
    this.open = false;
  }

  <template>
    <Popover
      @title="Quick actions"
      @open={{this.open}}
      @onToggle={{this.setOpen}}
      @onClose={{this.close}}
    >
      <:trigger as |toggle isOpen|>
        <Button @text="Unit actions" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
      </:trigger>
      <:body>
        <Text @text="Edit, duplicate, or archive this unit." />
      </:body>
      <:footer>
        <Button @text="Close" @size="sm" @variant="ghost" @onClick={{this.close}} />
      </:footer>
    </Popover>
    <span class="wu-text sm muted">Open: {{this.open}}</span>
  </template>
}
