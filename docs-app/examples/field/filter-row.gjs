import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Field from '@wovenui/ember/components/field';
import Dropdown from '@wovenui/ember/components/dropdown';
import Input from '@wovenui/ember/components/input';
import Button from '@wovenui/ember/components/button';

export default class FilterRowExample extends Component {
  @tracked status = '';
  @tracked search = '';

  statuses = [
    { value: '', label: 'All' },
    { value: 'active', label: 'Active' },
    { value: 'archived', label: 'Archived' },
  ];

  @action
  setStatus(value) {
    this.status = value;
  }

  @action
  setSearch(value) {
    this.search = value;
  }

  @action
  clear() {
    this.status = '';
    this.search = '';
  }

  <template>
    <div class="wu-filter-row">
      <Field @label="Status">
        <Dropdown
          @align="start"
          @value={{this.status}}
          @onSelect={{this.setStatus}}
          @options={{this.statuses}}
          @placeholder="All"
        />
      </Field>
      <Field @label="Search">
        <Input @value={{this.search}} @onInput={{this.setSearch}} @placeholder="Name or ID" />
      </Field>
      <div class="wu-field">
        <label class="wu-field-label visually-hidden">Actions</label>
        <Button @text="Clear" @onClick={{this.clear}} />
      </div>
    </div>
  </template>
}
