import Component from '@glimmer/component';
import { action } from '@ember/object';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';

/**
 * @component Woven::Radio
 * One native radio with its label; a set shares a name.
 *
 * The radio is controlled: derive `@checked` from the group value and update it from `@onChange`,
 * which fires only when this radio becomes checked. The invalid state of a set belongs to the
 * group: `Woven::FieldGroup` writes `aria-invalid`; `@status` marks this input only.
 *
 * @renders wu-radio, wu-radio-input, wu-radio-label
 * @arg name {string} - Native name shared by every radio in the set
 * @arg value {string} - Native value, reported to `@onChange`
 * @arg checked {boolean} - Checked state
 * @arg label {string} - Label in `wu-radio-label` when no default block is given
 * @arg disabled {boolean} [false] - Native disabled; the kit dims the control and label
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`
 * @arg status {error | warning | success} - Written as `data-wu-status` on this input only; no `aria-invalid`
 * @arg invalid {boolean} [false] - Alias of `@status="error"`
 * @arg valid {boolean} [false] - Alias of `@status="success"`
 * @arg describedBy {string} - `aria-describedby` on the input, for a message outside a field
 * @callback onChange (value, event) - Called with this radio's `@value` when it becomes checked
 * @block default - Label content in `wu-radio-label`; wins over `@label`
 * @attribute ...attributes - Lands on the `label` element that wraps the input
 * @state data-wu-status - The resolved status on the input
 * @example hbs
 *   <Woven::Radio @name="status" @value="rented" @label="Rented" @checked={{eq this.status "rented"}} @onChange={{this.setStatus}} />
 * @example hbs
 *   <Woven::Radio @name="type" @value="villa" @checked={{eq this.type "villa"}} @onChange={{this.setType}}>Villa</Woven::Radio>
 * @example hbs
 *   <Woven::Radio @name="locked" @disabled={{true}} @label="Disabled" />
 * @since 1.0.0
 */
export default class WovenRadioComponent extends Component {
  <template>
    <label class={{this.classes}} data-test-wu-radio ...attributes>
      <input
        type="radio"
        class="wu-radio-input"
        checked={{@checked}}
        value={{@value}}
        name={{@name}}
        disabled={{@disabled}}
        data-wu-status={{this.status}}
        aria-describedby={{@describedBy}}
        data-test-wu-radio-input
        {{on "change" this.handleChange}}
      />
      {{#if (has-block)}}
        <span class="wu-radio-label" data-test-wu-radio-label>{{yield}}</span>
      {{else if @label}}
        <span class="wu-radio-label" data-test-wu-radio-label>{{@label}}</span>
      {{/if}}
    </label>
  </template>

  get classes() {
    return ['wu-radio', SIZE_MAP[this.args.size]].filter(Boolean).join(' ');
  }

  // Invalid state belongs to the group (ARIA): Woven::FieldGroup writes aria-invalid; `@status` only marks this input.
  get status() {
    return resolveStatus(this.args);
  }

  @action
  handleChange(event) {
    if (event.target.checked) {
      this.args.onChange?.(this.args.value, event);
    }
  }
}
