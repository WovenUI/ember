import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class IconOnlyExample extends Component {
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
      @iconOnly={{true}}
    />
  </template>
}
