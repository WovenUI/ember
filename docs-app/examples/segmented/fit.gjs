import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class FitExample extends Component {
  @tracked value = 'all';

  options = [
    { id: 'all', label: 'All' },
    { id: 'occupied', label: 'Occupied' },
    { id: 'notice', label: 'Under notice' },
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
      @fit={{true}}
    />
  </template>
}
