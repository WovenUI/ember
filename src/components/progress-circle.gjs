import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
import { SIZE_MAP } from './-constants.js';

// Ring roles the kit supports; brand is the default ring. strokeWidth has no kit equivalent.
const ROLES = ['success', 'danger', 'warning', 'info'];

/**
 * @component Woven::ProgressCircle
 * Shows a percentage as a ring, with an optional value at its center.
 *
 * Renders an element with `role="progressbar"` and sets `--wu-progress-circle--Value` for the kit
 * ring. The value is clamped to 0 through 100; non-numeric input renders 0.
 *
 * @renders wu-progress-circle, wu-progress-circle-label
 * @arg value {number} [0] - Percentage, clamped to 0 through 100
 * @arg variant {success | danger | warning | info} - Kit role modifier for the ring; brand, secondary and unknown values render the default brand ring
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`; omit for the default size
 * @arg showText {boolean} [false] - Renders the value with a percent sign in `wu-progress-circle-label` at the center
 * @attribute ...attributes - Lands on the `wu-progress-circle` element; pass `aria-label` to name it
 * @state aria-valuenow - The clamped value, with `aria-valuemin` 0 and `aria-valuemax` 100, on the progressbar
 * @example hbs
 *   <Woven::ProgressCircle @value={{75}} @showText={{true}} />
 * @example hbs
 *   <Woven::ProgressCircle @value={{45}} @variant="success" @showText={{true}} @size="sm" />
 * @since 1.0.0
 */
export default class WovenProgressCircleComponent extends Component {
  <template>
    <div
      class={{this.classes}}
      role="progressbar"
      aria-valuenow={{this.value}}
      aria-valuemin="0"
      aria-valuemax="100"
      style={{this.style}}
      data-test-wu-progress-circle
      ...attributes
    >
      {{#if this.showText}}
        <span class="wu-progress-circle-label" data-test-wu-progress-circle-label>{{this.displayLabel}}</span>
      {{/if}}
    </div>
  </template>

  get classes() {
    const parts = ['wu-progress-circle'];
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

  get style() {
    return htmlSafe(`--wu-progress-circle--Value: ${this.value}`);
  }

  get showText() {
    return Boolean(this.args.showText);
  }

  get displayLabel() {
    return `${this.value}%`;
  }
}
