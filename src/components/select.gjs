import Component from '@glimmer/component';
import { action } from '@ember/object';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';

/**
 * @component Woven::Select
 * A native select built from a list of options.
 *
 * Options are strings, or objects with `value` and `label`. An option is selected when its value
 * strictly equals `@value`. `@onChange` receives the native value, which is always a string.
 *
 * @renders wu-select
 * @arg options {array} [[]] - Strings, or objects with `value` and `label`
 * @arg value {string | number} - Selected option value, compared with `===`
 * @arg placeholder {string} - Renders a disabled first option, selected while no option matches `@value`
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`
 * @arg disabled {boolean} [false] - Native disabled
 * @arg status {error | warning | success} - Written as `data-wu-status`; error also sets `aria-invalid`; wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias of `@status="error"`
 * @arg valid {boolean} [false] - Alias of `@status="success"`
 * @callback onChange (value, event) - Selection changed; the value is the option value as a string
 * @attribute ...attributes - Lands on the `select` element
 * @state aria-invalid - `true` while the status is error
 * @state data-wu-status - The resolved status
 * @example hbs
 *   <Woven::Select @value={{this.region}} @options={{this.regions}} @onChange={{this.setRegion}} />
 * @example hbs
 *   <Woven::Select @size="sm" @options={{this.types}} @placeholder="Choose a property type" />
 * @since 1.0.0
 */
export default class WovenSelectComponent extends Component {
  <template>
    <select
      class={{this.classes}}
      disabled={{@disabled}}
      aria-invalid={{if this.isInvalid "true"}}
      data-wu-status={{this.status}}
      data-test-wu-select
      {{on "change" this.handleChange}}
      ...attributes
    >
      {{#if @placeholder}}
        <option value="" disabled selected={{unless this.hasSelection true}}>
          {{@placeholder}}
        </option>
      {{/if}}

      {{! Must not be named `option`: Glimmer would shadow the element as a component. }}
      {{#each this.normalizedOptions as |item|}}
        <option
          value={{item.value}}
          selected={{item.selected}}
          data-test-wu-select-option
        >{{item.label}}</option>
      {{/each}}
    </select>
  </template>

  get classes() {
    return ['wu-select', SIZE_MAP[this.args.size]].filter(Boolean).join(' ');
  }

  get status() {
    return resolveStatus(this.args);
  }

  get isInvalid() {
    return this.status === 'error';
  }

  // Resolves selection here, not in the template, so the template stays declarative.
  get normalizedOptions() {
    const options = this.args.options || [];
    return options.map((option) => {
      const isObject = option !== null && typeof option === 'object';
      const value = isObject ? option.value : option;
      const label = isObject ? option.label : option;
      return { value, label, selected: value === this.args.value };
    });
  }

  get hasSelection() {
    return this.normalizedOptions.some((option) => option.selected);
  }

  @action
  handleChange(event) {
    this.args.onChange?.(event.target.value, event);
  }
}
