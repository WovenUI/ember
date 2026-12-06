import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import Button from '@wovenui/ember/components/button';
import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';
import Select from '@wovenui/ember/components/select';
import Textarea from '@wovenui/ember/components/textarea';

const FILLED = {
  small: 'Riverside Tower',
  medium: 'Riverside Tower',
  large: 'Riverside Tower',
  search: 'South Congress',
  notes: 'Corner unit, river view',
  kind: 'villa',
};

const BLANK = {
  small: '',
  medium: '',
  large: '',
  search: '',
  notes: '',
  kind: '',
};

export default class FloatingExample extends Component {
  @tracked values = { ...BLANK };

  kinds = [
    { value: 'apartment', label: 'Apartment' },
    { value: 'villa', label: 'Villa' },
    { value: 'office', label: 'Office' },
  ];

  @action
  set(name, value) {
    this.values = { ...this.values, [name]: value };
  }

  @action
  fill() {
    this.values = { ...FILLED };
  }

  @action
  clear() {
    this.values = { ...BLANK };
  }

  <template>
    <div class="wu-form">
      <div class="flex gap-4">
        <Button @variant="brand" @text="Fill" @onClick={{this.fill}} />
        <Button @text="Clear" @onClick={{this.clear}} />
      </div>
      <Field @placeholder="Property name, small" @hint="Shown to tenants">
        <Input @size="sm" @value={{this.values.small}} @onInput={{fn this.set "small"}} />
      </Field>
      <Field @placeholder="Property name" @hint="Shown to tenants">
        <Input @value={{this.values.medium}} @onInput={{fn this.set "medium"}} />
      </Field>
      <Field @placeholder="Property name, large" @hint="Shown to tenants">
        <Input @size="lg" @value={{this.values.large}} @onInput={{fn this.set "large"}} />
      </Field>
      <Field @placeholder="Search area">
        <Input @prefixIcon="⌕" @value={{this.values.search}} @onInput={{fn this.set "search"}} />
      </Field>
      <Field @placeholder="Notes">
        <Textarea @value={{this.values.notes}} @onInput={{fn this.set "notes"}} />
      </Field>
      <Field @placeholder="Property kind" as |f|>
        <Select
          @options={{this.kinds}}
          @placeholder={{f.placeholder}}
          @value={{this.values.kind}}
          @onChange={{fn this.set "kind"}}
        />
      </Field>
    </div>
  </template>
}
