import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Autocomplete from '@wovenui/ember/components/autocomplete';
import Button from '@wovenui/ember/components/button';
import Dropdown from '@wovenui/ember/components/dropdown';
import Field from '@wovenui/ember/components/field';

export default class ComboboxExample extends Component {
  @tracked showError = false;

  kinds = [
    { value: 'apartment', label: 'Apartment' },
    { value: 'villa', label: 'Villa' },
    { value: 'office', label: 'Office' },
  ];

  buildings = [
    { id: '1', name: 'Riverside Tower' },
    { id: '2', name: 'Bay Square' },
    { id: '3', name: 'Elm Residence' },
  ];

  @action
  toggleError() {
    this.showError = !this.showError;
  }

  <template>
    <div class="wu-form">
      <div class="flex gap-4">
        <Button @text="Show or hide errors" @onClick={{this.toggleError}} />
      </div>
      <Field @label="Property kind" @status={{if this.showError "error"}} @hint={{if this.showError "Choose the property kind" "Pick one"}}>
        <Dropdown @options={{this.kinds}} @placeholder="Choose the property kind" />
      </Field>
      <Field @label="Building" @status={{if this.showError "error"}} @hint={{if this.showError "Choose a building" "Type to search"}}>
        <Autocomplete @options={{this.buildings}} @placeholder="Search buildings" />
      </Field>
    </div>
  </template>
}
