import Component from '@glimmer/component';
import { action } from '@ember/object';
import { htmlSafe } from '@ember/template';
import { resolveStatus } from './-field-status.js';
import { on } from '@ember/modifier';

const RESIZE = ['none', 'both', 'horizontal', 'vertical'];

// The CSS kit textarea has no sizes, so `@size` is accepted and ignored.
/**
 * @component Woven::Textarea
 * Multi-line text control with a validation status.
 *
 * Renders the kit `wu-textarea`, three rows by default. The kit textarea has no sizes, so there is
 * no size argument. A status writes `data-wu-status`; error also sets `aria-invalid`, the state the
 * kit styles.
 *
 * @renders wu-textarea
 * @arg value {string} - Current value; update it from `@onInput`
 * @arg rows {number} [3] - Visible rows
 * @arg resize {none | both | horizontal | vertical} - Inline CSS `resize`; unknown values leave the kit default
 * @arg placeholder {string} - Native placeholder
 * @arg disabled {boolean} [false] - Native `disabled`
 * @arg readonly {boolean} [false] - Native `readonly`
 * @arg maxlength {number} - Native `maxlength`
 * @arg status {error | warning | success} - Writes `data-wu-status`; error also sets `aria-invalid`; wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias of `@status="error"`
 * @arg valid {boolean} [false] - Alias of `@status="success"`
 * @callback onInput (value, event) - Every input event, with the string value first
 * @callback onChange (value, event) - Native change event, with the string value first
 * @attribute ...attributes - Lands on the `textarea`, after its own attributes, so a caller attribute wins
 * @state data-wu-status - The resolved status: error, warning or success
 * @state aria-invalid - "true" while the status is error
 * @example hbs
 *   <Woven::Textarea @value={{this.textareaValue}} @rows={{4}} @placeholder="Unit notes" @onInput={{this.updateTextarea}} />
 * @example hbs
 *   <Woven::Textarea @invalid={{true}} @value="Too long for this field" @rows={{2}} />
 * @example hbs
 *   <Woven::Textarea @maxlength={{80}} @rows={{2}} @placeholder="Max 80 characters" />
 * @since 1.0.0
 */
export default class WovenTextareaComponent extends Component {
  <template>
    <textarea
      class="wu-textarea"
      value={{@value}}
      placeholder={{@placeholder}}
      disabled={{@disabled}}
      readonly={{@readonly}}
      maxlength={{@maxlength}}
      rows={{if @rows @rows 3}}
      style={{this.resizeStyle}}
      aria-invalid={{if this.isInvalid "true"}}
      data-wu-status={{this.status}}
      data-test-wu-textarea
      {{on "input" this.handleInput}}
      {{on "change" this.handleChange}}
      ...attributes
    ></textarea>
  </template>

  get status() {
    return resolveStatus(this.args);
  }

  get isInvalid() {
    return this.status === 'error';
  }

  get resizeStyle() {
    if (!RESIZE.includes(this.args.resize)) {
      return undefined;
    }
    return htmlSafe(`resize: ${this.args.resize}`);
  }

  @action
  handleInput(event) {
    this.args.onInput?.(event.target.value, event);
  }

  @action
  handleChange(event) {
    this.args.onChange?.(event.target.value, event);
  }
}
