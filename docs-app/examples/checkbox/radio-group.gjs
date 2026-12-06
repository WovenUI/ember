import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq } from '@ember/helper';
import Radio from '@wovenui/ember/components/radio';

export default class RadioGroupExample extends Component {
  @tracked propertyType = 'apartment';

  @action
  update(value) {
    this.propertyType = value;
  }

  <template>
    <div class="wu-check-group">
      <Radio
        @name="property-type"
        @value="apartment"
        @checked={{eq this.propertyType "apartment"}}
        @label="Apartment"
        @onChange={{this.update}}
      />
      <Radio
        @name="property-type"
        @value="villa"
        @checked={{eq this.propertyType "villa"}}
        @label="Villa"
        @onChange={{this.update}}
      />
      <Radio
        @name="property-type"
        @value="townhouse"
        @checked={{eq this.propertyType "townhouse"}}
        @label="Townhouse"
        @onChange={{this.update}}
      />
    </div>
    <span class="wu-text sm muted">Selected: {{this.propertyType}}</span>
  </template>
}
