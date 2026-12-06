import Component from '@glimmer/component';
import { action } from '@ember/object';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import { forwardName } from './checkbox.gjs';

/**
 * @component Woven::Toggle
 * On and off switch built on a native checkbox with `role="switch"`.
 *
 * Renders a kit `wu-toggle` label around a `wu-toggle-input` checkbox; the default block becomes
 * the `wu-toggle-label` text. Controlled: update `@checked` from `@onChange`. The native checked
 * state is what assistive technology reads, so no `aria-checked` is set.
 *
 * @renders wu-toggle, wu-toggle-input, wu-toggle-label
 * @arg checked {boolean} - On or off state; controlled
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg` switch and label; xs renders sm and xl renders lg; omitted renders the kit default
 * @arg disabled {boolean} [false] - Native `disabled`; the kit dims the switch
 * @arg required {boolean} [false] - Sets `aria-required="true"` on the input
 * @arg status {error | warning | success} - Writes `data-wu-status` on the input; error also sets `aria-invalid`; wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias of `@status="error"`
 * @arg valid {boolean} [false] - Alias of `@status="success"`
 * @arg describedBy {string} - `aria-describedby` on the input
 * @callback onChange (checked, event) - Native change event, with the new checked boolean first
 * @block default - Label text in the kit `wu-toggle-label`, inside the label element
 * @attribute ...attributes - Lands on the `wu-toggle` label, not on the input; `aria-label` and `aria-labelledby` are moved to the input
 * @state data-wu-status - On the input: the resolved status
 * @state aria-invalid - On the input: "true" while the status is error
 * @state aria-required - On the input: "true" while `@required` is set
 * @example hbs
 *   <Woven::Toggle @checked={{this.toggleValue}} @onChange={{this.updateToggle}} />
 * @example hbs
 *   <Woven::Toggle @size="sm" @checked={{this.toggleValue}} @onChange={{this.updateToggle}}>Small</Woven::Toggle>
 * @example hbs
 *   <Woven::Toggle @disabled={{true}} @checked={{true}} />
 * @since 1.0.0
 */
export default class WovenToggleComponent extends Component {
  <template>
    <label class={{this.classes}} data-test-wu-toggle ...attributes {{forwardName}}>
      {{! A native checkbox exposes its own checked state to role="switch"; aria-checked would duplicate it. }}
      {{! template-lint-disable require-mandatory-role-attributes }}
      <input
        type="checkbox"
        role="switch"
        class="wu-toggle-input"
        checked={{@checked}}
        disabled={{@disabled}}
        aria-invalid={{if this.isInvalid "true"}}
        data-wu-status={{this.status}}
        aria-describedby={{@describedBy}}
        aria-required={{if @required "true"}}
        data-test-wu-toggle-input
        {{on "change" this.handleChange}}
      />
      {{#if (has-block)}}
        <span class="wu-toggle-label">{{yield}}</span>
      {{/if}}
    </label>
  </template>

  get classes() {
    return ['wu-toggle', SIZE_MAP[this.args.size]].filter(Boolean).join(' ');
  }

  get status() {
    return resolveStatus(this.args);
  }

  get isInvalid() {
    return this.status === 'error';
  }

  @action
  handleChange(event) {
    this.args.onChange?.(event.target.checked, event);
  }
}
