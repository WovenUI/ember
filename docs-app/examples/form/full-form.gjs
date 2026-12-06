import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq, fn } from '@ember/helper';
import { on } from '@ember/modifier';
import { schedule } from '@ember/runloop';
import { or } from 'ember-truth-helpers';
import Alert from '@wovenui/ember/components/alert';
import Button from '@wovenui/ember/components/button';
import Card from '@wovenui/ember/components/card';
import Checkbox from '@wovenui/ember/components/checkbox';
import Field from '@wovenui/ember/components/field';
import FieldGroup from '@wovenui/ember/components/field-group';
import FormActions from '@wovenui/ember/components/form-actions';
import Input from '@wovenui/ember/components/input';
import Radio from '@wovenui/ember/components/radio';
import Select from '@wovenui/ember/components/select';
import Textarea from '@wovenui/ember/components/textarea';
import Toggle from '@wovenui/ember/components/toggle';

const BLANK = {
  city: '',
  location: '',
  propertyNumber: '',
  kind: '',
  price: '',
  bedrooms: '',
  bathrooms: '',
  description: '',
  status: '',
  featPool: false,
  featGym: false,
  featParking: false,
  publish: false,
};

export default class FullFormExample extends Component {
  @tracked fields = { ...BLANK };
  @tracked errors = {};
  @tracked saved = false;

  kinds = [
    { value: 'apartment', label: 'Apartment' },
    { value: 'villa', label: 'Villa' },
    { value: 'office', label: 'Office' },
  ];

  @action
  setField(name, value) {
    this.fields = { ...this.fields, [name]: value };
    if (this.errors[name]) {
      this.errors = { ...this.errors, [name]: undefined };
    }
    this.saved = false;
  }

  @action
  save(event) {
    event.preventDefault();
    const form = event.currentTarget;
    const f = this.fields;
    const errors = {};
    if (!f.city.trim()) {
      errors.city = 'Enter a city';
    }
    if (!f.location.trim()) {
      errors.location = 'Enter a location';
    }
    if (!f.propertyNumber.trim()) {
      errors.propertyNumber = 'Enter a property number';
    }
    if (!f.kind) {
      errors.kind = 'Choose the property kind';
    }
    if (!f.status) {
      errors.status = 'Choose a status';
    }
    if (f.price !== '' && !(Number(f.price) > 0)) {
      errors.price = 'Enter a rent greater than 0';
    }
    this.errors = errors;
    this.saved = Object.keys(errors).length === 0;
    if (!this.saved) {
      schedule('afterRender', () => form.querySelector('[aria-invalid="true"]')?.focus());
    }
  }

  @action
  reset() {
    this.fields = { ...BLANK };
    this.errors = {};
    this.saved = false;
  }

  <template>
    {{#if this.saved}}
      <Alert @variant="success" @title="Saved (demo only)" role="status" />
    {{/if}}

    <Card @title="New property">
      <form class="wu-form reserve-space" novalidate {{on "submit" this.save}}>
        <Field @label="City" @required={{true}} @status={{if this.errors.city "error"}} @hint={{this.errors.city}}>
          <Input @value={{this.fields.city}} @onInput={{fn this.setField "city"}} />
        </Field>

        <Field @label="Location" @required={{true}} @status={{if this.errors.location "error"}} @hint={{this.errors.location}}>
          <Input @value={{this.fields.location}} @onInput={{fn this.setField "location"}} />
        </Field>

        <Field @label="Property number" @required={{true}} @status={{if this.errors.propertyNumber "error"}} @hint={{this.errors.propertyNumber}}>
          <Input @value={{this.fields.propertyNumber}} @onInput={{fn this.setField "propertyNumber"}} />
        </Field>

        <Field @label="Property kind" @required={{true}} @status={{if this.errors.kind "error"}} @hint={{this.errors.kind}}>
          <Select
            @options={{this.kinds}}
            @placeholder="Choose the property kind"
            @value={{this.fields.kind}}
            @onChange={{fn this.setField "kind"}}
          />
        </Field>

        <Field @label="Monthly rent" @status={{if this.errors.price "error"}} @hint={{or this.errors.price "In US dollars"}}>
          <Input @type="number" @value={{this.fields.price}} @onInput={{fn this.setField "price"}} />
        </Field>

        <div class="wu-field-row">
          <Field @label="Bedrooms">
            <Input @type="number" @value={{this.fields.bedrooms}} @onInput={{fn this.setField "bedrooms"}} />
          </Field>
          <Field @label="Bathrooms">
            <Input @type="number" @value={{this.fields.bathrooms}} @onInput={{fn this.setField "bathrooms"}} />
          </Field>
        </div>

        <Field @label="Description">
          <Textarea @value={{this.fields.description}} @onInput={{fn this.setField "description"}} />
        </Field>

        <FieldGroup @label="Status" @required={{true}} @status={{if this.errors.status "error"}} @hint={{this.errors.status}}>
          <div class="wu-check-group">
            <Radio @name="form-status" @value="available" @label="Available" @checked={{eq this.fields.status "available"}} @onChange={{fn this.setField "status"}} />
            <Radio @name="form-status" @value="rented" @label="Rented" @checked={{eq this.fields.status "rented"}} @onChange={{fn this.setField "status"}} />
            <Radio @name="form-status" @value="maintenance" @label="Maintenance" @checked={{eq this.fields.status "maintenance"}} @onChange={{fn this.setField "status"}} />
          </div>
        </FieldGroup>

        <FieldGroup @label="Features">
          <div class="wu-check-group">
            <Checkbox @label="Pool" @checked={{this.fields.featPool}} @onChange={{fn this.setField "featPool"}} />
            <Checkbox @label="Gym" @checked={{this.fields.featGym}} @onChange={{fn this.setField "featGym"}} />
            <Checkbox @label="Parking" @checked={{this.fields.featParking}} @onChange={{fn this.setField "featParking"}} />
          </div>
        </FieldGroup>

        <Field @label="Publish listing">
          <Toggle @checked={{this.fields.publish}} @onChange={{fn this.setField "publish"}} />
        </Field>

        <FormActions>
          <Button @variant="brand" @type="submit" @text="Save" />
          <Button @text="Reset" @onClick={{this.reset}} />
        </FormActions>
      </form>
    </Card>
  </template>
}
