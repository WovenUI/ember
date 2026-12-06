import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Segmented from '@wovenui/ember/components/segmented';

export default class MultipleExample extends Component {
  @tracked value = ['parking', 'pool'];

  options = [
    { id: 'parking', label: 'Parking', icon: 'car' },
    { id: 'pool', label: 'Pool', icon: 'swimming-pool' },
    { id: 'gym', label: 'Gym', icon: 'barbell' },
    { id: 'security', label: 'Security', icon: 'shield-check' },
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
      @multiple={{true}}
    />
    <span class="wu-text sm muted" data-test-woven-segmented-values>Selected: {{this.value}}</span>
  </template>
}
