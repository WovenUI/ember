import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Dropdown from '@wovenui/ember/components/dropdown';

const propertyTypeOptions = ['Villa', 'Apartment', 'Townhouse'];

export default class CreateExample extends Component {
  @tracked created = [];

  get options() {
    return [...propertyTypeOptions, ...this.created];
  }

  @action
  create(term) {
    const option = { value: term.toLowerCase(), label: term };
    this.created = [...this.created, option];
    return option;
  }

  <template>
    <Dropdown
      @filterable={{true}}
      @allowCreate={{true}}
      @options={{this.options}}
      @placeholder="Pick or add a type"
      @onCreate={{this.create}}
    />
  </template>
}
