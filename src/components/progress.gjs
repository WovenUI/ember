import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { SIZE_MAP } from './-constants.js';

// Fill roles the kit supports; brand is the default fill. striped has no kit equivalent.
const ROLES = ['success', 'danger', 'warning', 'info'];

/**
 * @component Woven::Progress
 * Shows how far a task has run as a native progress bar.
 *
 * Renders a native `progress` with `max="100"`. Without a value attribute (`@indeterminate`) the
 * kit shows its sliding segment. The value is clamped to 0 through 100; non-numeric input renders 0.
 *
 * @renders wu-progress, wu-progress-label
 * @arg value {number} [0] - Native value, clamped to 0 through 100
 * @arg variant {success | danger | warning | info} - Kit role modifier for the fill; brand, secondary and unknown values render the default brand fill
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`; omit for the default height
 * @arg indeterminate {boolean} [false] - Omits the value attribute, so the kit shows its sliding segment
 * @arg showText {boolean} [false] - Renders a `wu-progress-label` above the bar, linked with `for`
 * @arg label {string} - Label text when `@showText` is set; defaults to the value with a percent sign
 * @attribute ...attributes - Lands on the `progress` element, not on the label; pass `aria-label` when there is no visible label
 * @example hbs
 *   <Woven::Progress @value={{35}} @showText={{true}} @label="7 of 20 units" />
 * @example hbs
 *   <Woven::Progress @value={{60}} @variant="success" @size="lg" />
 * @example hbs
 *   <Woven::Progress @indeterminate={{true}} aria-label="Loading" />
 * @since 1.0.0
 */
export default class WovenProgressComponent extends Component {
  <template>
    {{! Native progress per the kit; no value attribute means indeterminate. }}
    {{#if this.showText}}
      <label class="wu-progress-label" for={{this.id}} data-test-wu-progress-label>
        <span>{{this.displayLabel}}</span>
      </label>
    {{/if}}
    {{#if @indeterminate}}
      <progress
        id={{this.id}}
        class={{this.classes}}
        max="100"
        data-test-wu-progress
        ...attributes
      ></progress>
    {{else}}
      <progress
        id={{this.id}}
        class={{this.classes}}
        value={{this.value}}
        max="100"
        data-test-wu-progress
        ...attributes
      ></progress>
    {{/if}}
  </template>

  id = `${guidFor(this)}-progress`;

  get classes() {
    const parts = ['wu-progress'];
    const size = SIZE_MAP[this.args.size];

    if (ROLES.includes(this.args.variant)) {
      parts.push(this.args.variant);
    }
    if (size) {
      parts.push(size);
    }

    return parts.join(' ');
  }

  get value() {
    const raw = Number(this.args.value);
    if (Number.isNaN(raw)) {
      return 0;
    }
    return Math.min(100, Math.max(0, raw));
  }

  get showText() {
    return Boolean(this.args.showText);
  }

  get displayLabel() {
    return this.args.label ?? `${this.value}%`;
  }
}
