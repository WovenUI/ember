import Component from '@glimmer/component';
import { action } from '@ember/object';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import InputControl from './input-control.gjs';
import { on } from '@ember/modifier';

const LTR_TYPES = ['tel', 'number', 'email', 'url'];

/**
 * @component Woven::Input
 * Single-line text input, with optional prefix, suffix and clear button.
 *
 * The component is controlled: pass `@value` and update it from `@onInput`. With `@prefixIcon`,
 * `@suffixIcon` or `@clearable` the input sits inside a `wu-input-affix` wrapper, which then
 * carries the size; otherwise the size goes on the input. The one `input` element is rendered by
 * the inner `input-control` template in both layouts, so `...attributes` always reaches the input,
 * never the wrapper. The types `tel`, `number`, `email` and `url` are pinned to `dir="ltr"` so they
 * read correctly on a right to left page.
 *
 * `@inputmode` picks the on-screen keyboard: phones use `type="tel"` with `inputmode="tel"`;
 * codes, OTPs, check and postal numbers use `type="text"` with `inputmode="numeric"` (and
 * `pattern="[0-9]*"`); money and quantities keep `type="number"`.
 *
 * @renders wu-input, wu-input-affix, wu-input-prefix, wu-input-suffix, wu-input-clear
 * @arg value {string | number} - Current value
 * @arg type {string} [text] - Native input type
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`, on the affix wrapper when there is one; xs renders sm and xl renders lg
 * @arg placeholder {string} - Native placeholder
 * @arg inputmode {string} - Native `inputmode`: tel for phones, numeric for codes and postal numbers
 * @arg disabled {boolean} [false] - Native `disabled`; hides the clear button
 * @arg readonly {boolean} [false] - Native `readonly`; hides the clear button
 * @arg maxlength {number} - Native `maxlength`
 * @arg autocomplete {string} [off] - Native `autocomplete` token
 * @arg status {error | warning | success} - Sets `data-wu-status`; error also sets `aria-invalid="true"`, the only state the kit styles. Wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`; ignored when `@invalid` is set
 * @arg clearable {boolean} [false] - Shows the `wu-input-clear` button while there is a value and the input is neither disabled nor read only; clearing moves focus to the input
 * @arg prefixIcon {string} - Text or glyph in `wu-input-prefix`, `aria-hidden`
 * @arg suffixIcon {string} - Text or glyph in `wu-input-suffix`, `aria-hidden`; replaced by the clear button while it shows
 * @callback onInput (value, event) - Every input event, with the string value first; the clear button calls it with an empty string and no event
 * @callback onChange (value, event) - Native change event, on blur or Enter
 * @callback onClear () - Clear button pressed, after `@onInput` with an empty string
 * @attribute ...attributes - Lands on the `input`, also inside the affix wrapper
 * @state aria-invalid - `true` on the input while the status is error
 * @state data-wu-status - The resolved status on the input
 * @state dir - `ltr` on the input for tel, number, email and url types
 * @example hbs
 *   <Woven::Input @value={{this.name}} @placeholder="Property name" @onInput={{this.updateName}} />
 * @example hbs
 *   <Woven::Input @value={{this.query}} @prefixIcon="⌕" @clearable={{true}} @onInput={{this.updateQuery}} />
 * @example hbs
 *   <Woven::Input @type="tel" @inputmode="tel" @value={{this.phone}} @onInput={{this.updatePhone}} />
 * @example hbs
 *   <Woven::Input @invalid={{true}} @size="sm" @value="-100" />
 * @since 1.0.0
 */
export default class WovenInputComponent extends Component {
  <template>
    {{#if this.hasAffix}}
      <div class={{this.affixClasses}} data-test-wu-input-affix>
        {{#if @prefixIcon}}
          <span class="wu-input-prefix" aria-hidden="true">{{@prefixIcon}}</span>
        {{/if}}

        <this.InputControl @control={{this}} @class="wu-input" ...attributes />

        {{#if this.showClear}}
          <button
            type="button"
            class="wu-input-clear"
            aria-label="Clear input"
            data-test-wu-input-clear
            {{on "click" this.handleClear}}
          ></button>
        {{else if @suffixIcon}}
          <span class="wu-input-suffix" aria-hidden="true">{{@suffixIcon}}</span>
        {{/if}}
      </div>
    {{else}}
      <this.InputControl @control={{this}} @class={{this.classes}} ...attributes />
    {{/if}}
  </template>

  InputControl = InputControl;

  get size() {
    return SIZE_MAP[this.args.size] ?? null;
  }

  // Sizes go on the affix wrapper when there is one, as the CSS kit expects.
  get hasAffix() {
    return Boolean(
      this.args.prefixIcon || this.args.suffixIcon || this.args.clearable,
    );
  }

  get affixClasses() {
    return ['wu-input-affix', this.size].filter(Boolean).join(' ');
  }

  get classes() {
    return ['wu-input', this.size].filter(Boolean).join(' ');
  }

  get status() {
    return resolveStatus(this.args);
  }

  get isInvalid() {
    return this.status === 'error';
  }

  get type() {
    return this.args.type || 'text';
  }

  // Numbers, phones and addresses read LTR inside an RTL page.
  get dir() {
    return LTR_TYPES.includes(this.type) ? 'ltr' : undefined;
  }

  get hasValue() {
    const value = this.args.value;
    return value !== undefined && value !== null && value !== '';
  }

  // No hover gate: that would keep the button out of tab order for keyboard and touch users.
  get showClear() {
    return Boolean(
      this.args.clearable &&
        !this.args.disabled &&
        !this.args.readonly &&
        this.hasValue,
    );
  }

  @action
  handleInput(event) {
    this.args.onInput?.(event.target.value, event);
  }

  @action
  handleChange(event) {
    this.args.onChange?.(event.target.value, event);
  }

  // The button leaves with the value, so focus moves to the input first instead of dropping to the body.
  @action
  handleClear(event) {
    event.currentTarget.parentElement.querySelector('.wu-input')?.focus();
    this.args.onInput?.('');
    this.args.onClear?.();
  }
}
