import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import { guidFor } from '@ember/object/internals';
import {
  applyDescribedBy,
  applyRequired,
  applyStatus,
  messageIds,
  resolveStatus,
} from './-field-status.js';
import FieldMessage from './field-message.gjs';

const NATIVE_CONTROLS = 'input, textarea, select';
const FALLBACK_CONTROLS = '[role="combobox"], [role="listbox"], button';
const LABELS = '.wu-field-label';
const TEXT_CONTROLS = ['INPUT', 'TEXTAREA'];
const VALUE_CONTROLS = ['INPUT', 'TEXTAREA', 'SELECT'];

/**
 * @component Woven::Field
 * Wraps one control with its label and message, and wires them together.
 *
 * The control is the first native `input`, `textarea` or `select` in the block, else the first
 * combobox, listbox or button. It receives, reactively: the label link (`for` and `id` for a
 * native control, `aria-labelledby` otherwise), `aria-invalid="true"` while the status is error,
 * `aria-describedby` (the active message id, then ids the caller already set), `aria-required="true"`
 * while `@required` is set, and `data-wu-field-status`. A control given its own `@status`,
 * `@invalid` or `@valid` keeps it.
 *
 * Without `@label`, `@placeholder` becomes a floating label inside the control that rises on focus
 * or once there is a value, typed or set in code; the native placeholder is set to a single space.
 * The raised state is pure CSS: `:placeholder-shown` for an input or textarea, the checked option
 * for a select (the empty-value placeholder option counts as no value), and always raised for a
 * custom control. Put format guidance in `@hint`, since a floating label leaves no room for an example.
 *
 * @renders wu-field, wu-field-label, wu-field-label-row, wu-field-help, wu-popover, wu-field-message
 * @arg label {string} - Static label above the control, kit `wu-field-label`
 * @arg placeholder {string} - Without `@label`: floating label text inside the control, kit `floating`
 * @arg hint {string} - Message under the control: helper text, or the error while `@status` is error. Passing it, even undefined, reserves the message line (kit `reserve-space`)
 * @arg status {error | warning | success} - Validation status written onto the control and the tone of `@hint`; error sets `aria-invalid="true"`. Wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`
 * @arg required {boolean} [false] - Sets `aria-required="true"` on the control; the kit draws the label asterisk from it
 * @arg horizontal {boolean} [false] - Kit `horizontal` modifier: label beside the control; ignored in floating mode
 * @arg tooltip {string} - Adds the kit `wu-field-help` button beside the label, opening this text in a native `wu-popover`; needs `@label`
 * @block default - The control; yields a hash: `status`, `invalid`, `valid`, `required`, `controlId`, `labelId`, `hintId`, `errorId`, `describedBy` and `placeholder` (a single space in floating mode, for a Select or Autocomplete)
 * @attribute ...attributes - Lands on the `wu-field` element
 * @example hbs
 *   <Woven::Field @label="Email" @status={{if this.errors.email "error"}} @hint={{or this.errors.email "We never share it."}} @required={{true}}>
 *     <Woven::Input @type="email" @value={{this.email}} />
 *   </Woven::Field>
 * @example hbs
 *   <Woven::Field @placeholder="Building" as |field|>
 *     <Woven::Select @options={{this.buildings}} @placeholder={{field.placeholder}} />
 *   </Woven::Field>
 * @since 1.0.0
 */
export default class WovenFieldComponent extends Component {
  <template>
    <div
      class={{this.classes}}
      data-test-wu-field
      {{this.linkControl}}
      ...attributes
    >
      {{#if this.floating}}
        <label
          class="wu-field-label"
          id={{this.floatLabelId}}
          data-test-wu-field-label
        >{{@placeholder}}</label>
      {{else if @label}}
        {{#if @tooltip}}
          {{! The help button sits outside the label, so the label text alone names the control. }}
          <div class="wu-field-label-row">
            <label
              class="wu-field-label"
              id={{this.labelId}}
              data-test-wu-field-label
            >{{@label}}</label>
            <button
              type="button"
              class="wu-field-help"
              popovertarget={{this.helpId}}
              aria-label="More information about {{@label}}"
              data-test-wu-field-help
            ></button>
          </div>
          <div
            class="wu-popover"
            id={{this.helpId}}
            popover
            data-test-wu-field-help-popover
          >{{@tooltip}}</div>
        {{else}}
          <label
            class="wu-field-label"
            id={{this.labelId}}
            data-test-wu-field-label
          >{{@label}}</label>
        {{/if}}
      {{/if}}

      {{yield this.api}}

      <FieldMessage
        @hint={{@hint}}
        @status={{this.status}}
        @hintId={{this.hintId}}
        @errorId={{this.errorId}}
      />
    </div>
  </template>

  labelId = `wu-field-label-${guidFor(this)}`;
  floatLabelId = `wu-field-float-label-${guidFor(this)}`;
  controlId = `wu-field-control-${guidFor(this)}`;
  hintId = `wu-field-hint-${guidFor(this)}`;
  errorId = `wu-field-error-${guidFor(this)}`;
  helpId = `wu-field-help-${guidFor(this)}`;

  get classes() {
    const parts = ['wu-field'];
    // Passed at all, even undefined, so a form keeps the line before its first message.
    if ('hint' in this.args) {
      parts.push('reserve-space');
    }
    if (this.floating) {
      parts.push('floating');
    } else if (this.args.horizontal) {
      parts.push('horizontal');
    }
    return parts.join(' ');
  }

  get floating() {
    return !this.args.label && Boolean(this.args.placeholder);
  }

  get status() {
    return resolveStatus(this.args);
  }

  get activeMessageIds() {
    return messageIds(this.args, this.status, this.hintId, this.errorId);
  }

  get api() {
    const status = this.status;
    return {
      status,
      invalid: status === 'error',
      valid: status === 'success',
      required: Boolean(this.args.required),
      controlId: this.controlId,
      labelId: this.floating ? this.floatLabelId : this.labelId,
      hintId: this.hintId,
      errorId: this.errorId,
      describedBy: this.activeMessageIds.join(' ') || undefined,
      placeholder: this.floating ? ' ' : undefined,
    };
  }

  findControl(element) {
    const native = element.querySelector(NATIVE_CONTROLS);
    if (native) {
      return native;
    }
    // The help button is a button inside the field but never the control.
    return (
      Array.from(element.querySelectorAll(FALLBACK_CONTROLS)).find(
        (candidate) => !candidate.classList.contains('wu-field-help'),
      ) ?? null
    );
  }

  linkLabel(label, control) {
    if (VALUE_CONTROLS.includes(control.tagName)) {
      if (!control.id) {
        control.id = this.controlId;
      }
      if (!label.getAttribute('for')) {
        label.setAttribute('for', control.id);
      }
      return;
    }
    if (
      !control.getAttribute('aria-label') &&
      !control.getAttribute('aria-labelledby')
    ) {
      control.setAttribute('aria-labelledby', label.id);
    }
  }

  // Reads every tracked input before any early return, so each change re-runs it.
  linkControl = modifier((element) => {
    const status = this.status;
    const required = Boolean(this.args.required);
    const describedBy = this.activeMessageIds;
    const floating = this.floating;

    const control = this.findControl(element);
    if (!control) {
      return;
    }

    const label = element.querySelector(LABELS);
    if (label) {
      this.linkLabel(label, control);
    }

    applyStatus(control, status);
    applyRequired(control, required);
    applyDescribedBy(control, [this.hintId, this.errorId], describedBy);

    // The kit raises the floating label from `:placeholder-shown`, which needs a placeholder.
    if (floating && TEXT_CONTROLS.includes(control.tagName)) {
      control.setAttribute('placeholder', ' ');
    }
  });
}
