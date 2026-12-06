import Component from '@glimmer/component';
import { action } from '@ember/object';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import didUpdate from '@ember/render-modifiers/modifiers/did-update';
import { modifier } from 'ember-modifier';

const NAME_ATTRIBUTES = ['aria-label', 'aria-labelledby'];

// `...attributes` lands on the label, but an accessible name belongs on the input, so it is moved there; Toggle shares it.
export const forwardName = modifier((label) => {
  const input = label.querySelector('input');
  const move = () => {
    NAME_ATTRIBUTES.forEach((name) => {
      if (!label.hasAttribute(name)) return;
      input.setAttribute(name, label.getAttribute(name));
      label.removeAttribute(name);
    });
  };
  move();
  const observer = new MutationObserver(move);
  observer.observe(label, { attributes: true, attributeFilter: NAME_ATTRIBUTES });
  return () => observer.disconnect();
});

/**
 * @component Woven::Checkbox
 * Toggles one boolean option with a native checkbox inside its label.
 *
 * Controlled: `@checked` sets the state and `@onChange` reports the new value; update it there.
 * `@indeterminate` is written to the DOM property on insert and whenever it changes. Inside a
 * `Woven::Field` the field wires the label link, status and description; outside one, pass
 * `@status` and `@describedBy` directly.
 *
 * @renders wu-checkbox, wu-checkbox-input, wu-checkbox-label
 * @arg checked {boolean} - Checked state; controlled
 * @arg label {string} - Visible label inside the label element, kit `wu-checkbox-label`
 * @arg value {string} - Native `value` attribute
 * @arg disabled {boolean} [false] - Native `disabled` attribute; the kit dims the control and label
 * @arg indeterminate {boolean} [false] - Sets the DOM `indeterminate` property; the kit draws a dash
 * @arg size {xs | sm | md | lg | xl} [md] - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`, md adds no modifier
 * @arg required {boolean} [false] - Sets `aria-required="true"` on the input
 * @arg status {error | warning | success} - Written as `data-wu-status` on the input; error also sets `aria-invalid`; wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`
 * @arg describedBy {string} - `aria-describedby` on the input, for a message outside a Field
 * @callback onChange (checked, event) - Native change event, with the new checked boolean first
 * @attribute ...attributes - Lands on the `wu-checkbox` label element, not on the input; `aria-label` and `aria-labelledby` are moved to the input
 * @state aria-invalid - `true` on the input while the status is error
 * @state data-wu-status - The resolved status on the input
 * @state aria-required - `true` on the input while `@required` is set
 * @example hbs
 *   <Woven::Checkbox @checked={{this.includeArchived}} @label="Include archived units" @onChange={{this.updateCheckbox}} />
 * @example hbs
 *   <Woven::Checkbox @indeterminate={{true}} @label="Some selected" />
 * @example hbs
 *   <div class="wu-check-group">
 *     <Woven::Checkbox @size="sm" @checked={{true}} @label="Small" />
 *     <Woven::Checkbox @disabled={{true}} @label="Disabled unchecked" />
 *   </div>
 * @since 1.0.0
 */
export default class WovenCheckboxComponent extends Component {
  <template>
    <label class={{this.classes}} data-test-wu-checkbox ...attributes {{forwardName}}>
      <input
        type="checkbox"
        class="wu-checkbox-input"
        checked={{@checked}}
        value={{@value}}
        disabled={{@disabled}}
        aria-invalid={{if this.isInvalid "true"}}
        data-wu-status={{this.status}}
        aria-describedby={{@describedBy}}
        aria-required={{if @required "true"}}
        data-test-wu-checkbox-input
        {{on "change" this.handleChange}}
        {{didInsert this.syncIndeterminate}}
        {{didUpdate this.syncIndeterminate @indeterminate}}
      />
      {{#if @label}}
        <span class="wu-checkbox-label" data-test-wu-checkbox-label>{{@label}}</span>
      {{/if}}
    </label>
  </template>

  get classes() {
    return ['wu-checkbox', SIZE_MAP[this.args.size]].filter(Boolean).join(' ');
  }

  get status() {
    return resolveStatus(this.args);
  }

  get isInvalid() {
    return this.status === 'error';
  }

  // `indeterminate` is a DOM property, not an attribute, so it must be set directly on the element.
  @action
  syncIndeterminate(element) {
    element.indeterminate = Boolean(this.args.indeterminate);
  }

  @action
  handleChange(event) {
    this.args.onChange?.(event.target.checked, event);
  }
}
