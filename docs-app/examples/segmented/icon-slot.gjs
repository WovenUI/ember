import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class IconSlotExample extends Component {
  @tracked value = 'board';

  options = [
    { id: 'board', label: 'Board', icon: 'squares-four' },
    { id: 'list', label: 'List', icon: 'list' },
    { id: 'calendar', label: 'Calendar', icon: 'calendar-blank' },
    { id: 'map', label: 'Map', icon: 'map-trifold' },
  ];

  @action
  change(value) {
    this.value = value;
  }

  <template>
    <Segmented
      @options={{this.options}}
      @value={{this.value}}
      @onChange={{this.change}}
    >
      <:icon as |option|>
        <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true" data-icon={{option.icon}}>
          <rect x="1" y="1" width="10" height="10" rx="2" fill="none" stroke="currentColor" stroke-width="2" />
        </svg>
      </:icon>
    </Segmented>
  </template>
}
