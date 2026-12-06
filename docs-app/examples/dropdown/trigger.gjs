import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Dropdown from '@wovenui/ember/components/dropdown';

const rowActions = [
  { value: 'edit', label: 'Edit', icon: '✎' },
  { value: 'duplicate', label: 'Duplicate', icon: '⧉' },
  { value: 'archive', label: 'Archive', icon: '⌸', disabled: true },
  { separator: true },
  { value: 'delete', label: 'Delete', icon: '✕', danger: true },
];

export default class TriggerExample extends Component {
  @tracked result = 'none yet';

  @action
  run(value) {
    this.result = value;
  }

  <template>
    <Dropdown
      @options={{rowActions}}
      @onSelect={{this.run}}
      @searchable={{false}}
      @optionsAlign="center"
    >
      <:trigger as |toggle isOpen|>
        <Button
          @icon="dots-three"
          @shape="square"
          @onClick={{toggle}}
          aria-label="Row actions"
          aria-expanded={{if isOpen "true" "false"}}
        />
      </:trigger>
    </Dropdown>
    <span class="wu-text sm muted">Last action: {{this.result}}</span>
  </template>
}
