import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class FillExample extends Component {
  @tracked value = 'week';

  options = [
    { id: 'day', label: 'Day' },
    { id: 'week', label: 'Week' },
    { id: 'month', label: 'Month' },
    { id: 'year', label: 'Year', disabled: true },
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
      @fill={{true}}
    />
  </template>
}
