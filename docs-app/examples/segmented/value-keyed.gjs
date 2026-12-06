import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class ValueKeyedExample extends Component {
  @tracked value = 'week';

  options = [
    { value: 'day', label: 'Day' },
    { value: 'week', label: 'Week' },
    { value: 'month', label: 'Month' },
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
    />
  </template>
}
