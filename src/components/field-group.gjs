import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import { guidFor } from '@ember/object/internals';
import {
  applyNativeRequired,
  applyRequired,
  applyStatus,
  messageIds,
  resolveStatus,
} from './-field-status.js';
import FieldMessage from './field-message.gjs';

const CONTROLS = 'input, select, textarea, [role="combobox"]';

/**
 * @component Woven::FieldGroup
 * Groups related controls, usually checkboxes or radios, under one legend with one message.
 *
 * Renders a `fieldset` with a `legend`. Status reaches every child the way `Woven::Field` reaches
 * its one control: the group writes `aria-invalid` and `data-wu-field-status` onto each native
 * `input`, `select`, `textarea` or combobox inside it, and the control styles read those
 * attributes. A child given its own `@status`, `@invalid` or `@valid` keeps it. The message id goes
 * on the fieldset's `aria-describedby`, so the message is read when focus enters the group. The status is applied again whenever an argument changes; children added later receive
 * it on the next change. The message renders through `Woven::FieldMessage`.
 *
 * @renders wu-field-group, wu-field-group-legend, wu-field-message
 * @arg label {string} - Legend text in `wu-field-group-legend`
 * @arg required {boolean} [false] - Sets `required` on each radio and `aria-required="true"` on other controls directly in the group; the kit draws the legend asterisk from it
 * @arg hint {string} - Message for the set: helper text, or the error while `@status` is error
 * @arg status {error | warning | success} - Written onto every control inside and the tone of `@hint`; wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`
 * @block default - The controls; yields a hash: `status`, `invalid`, `valid`, `hintId`, `errorId` and `describedBy`
 * @attribute ...attributes - Lands on the `fieldset`
 * @state aria-describedby - The message id on the `fieldset`: the error id while the status is error, else the hint id
 * @state aria-invalid - `true` on each control without its own status while the status is error
 * @state data-wu-field-status - The resolved status on each control without its own status
 * @example hbs
 *   <Woven::FieldGroup @label="Payment method" @required={{true}} @status="error" @hint="Choose how the tenant pays">
 *     <div class="wu-check-group">
 *       <Woven::Radio @name="pay" @value="check" @label="Check" />
 *       <Woven::Radio @name="pay" @value="transfer" @label="Bank transfer" />
 *     </div>
 *   </Woven::FieldGroup>
 * @example hbs
 *   <Woven::FieldGroup @label="Amenities" @hint="Pick all that apply.">
 *     <Woven::Checkbox @label="Parking" @checked={{this.parking}} @onChange={{this.toggleParking}} />
 *     <Woven::Checkbox @label="Pool" @checked={{this.pool}} @onChange={{this.togglePool}} />
 *   </Woven::FieldGroup>
 * @since 1.0.0
 */
export default class WovenFieldGroupComponent extends Component {
  <template>
    <fieldset
      class="wu-field-group"
      aria-describedby={{this.describedBy}}
      data-test-wu-field-group
      {{this.applyToControls}}
      ...attributes
    >
      {{#if @label}}
        <legend
          class="wu-field-group-legend"
          data-test-wu-field-group-legend
        >{{@label}}</legend>
      {{/if}}

      {{yield this.api}}

      <FieldMessage
        @hint={{@hint}}
        @status={{this.status}}
        @hintId={{this.hintId}}
        @errorId={{this.errorId}}
      />
    </fieldset>
  </template>

  hintId = `wu-field-group-hint-${guidFor(this)}`;
  errorId = `wu-field-group-error-${guidFor(this)}`;

  get status() {
    return resolveStatus(this.args);
  }

  get describedBy() {
    return (
      messageIds(this.args, this.status, this.hintId, this.errorId).join(' ') ||
      undefined
    );
  }

  get api() {
    const status = this.status;
    return {
      status,
      invalid: status === 'error',
      valid: status === 'success',
      hintId: this.hintId,
      errorId: this.errorId,
      describedBy: this.describedBy,
    };
  }

  applyToControls = modifier((element) => {
    const status = this.status;
    const required = Boolean(this.args.required);
    element.querySelectorAll(CONTROLS).forEach((control) => {
      applyStatus(control, status);
      // A control in a nested field or group takes that wrapper's own marker.
      if (control.closest('.wu-field, .wu-field-group') !== element) {
        return;
      }
      // aria-required is not allowed on a radio; native required marks the radio set.
      if (control.type === 'radio') {
        applyNativeRequired(control, required);
      } else {
        applyRequired(control, required);
      }
    });
  });
}
