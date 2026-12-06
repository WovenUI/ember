import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Select from '@wovenui/ember/components/select';

export default class SelectObjectsExample extends Component {
  @tracked region = 'south-congress';

  regions = [
    { value: 'south-congress', label: 'South Congress' },
    { value: 'downtown', label: 'Downtown Austin' },
    { value: 'mueller', label: 'Mueller' },
  ];

  @action
  update(value) {
    this.region = value;
  }

  <template>
    <Select
      @value={{this.region}}
      @options={{this.regions}}
      @onChange={{this.update}}
      aria-label="Neighborhood"
    />
    <span class="wu-text sm muted">Value: {{this.region}}</span>
  </template>
}
