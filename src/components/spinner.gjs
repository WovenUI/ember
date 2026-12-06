import Component from '@glimmer/component';
import { SIZE_MAP } from './-constants.js';

/**
 * @component Woven::Spinner
 * An indeterminate loading indicator.
 *
 * Renders a `span` with `role="status"` and `aria-label="Loading"`. It draws in the current text
 * color, so a parent text color tints it.
 *
 * @renders wu-spinner
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`; omit for the default size
 * @attribute ...attributes - Lands on the `span`; pass `aria-label` to replace "Loading"
 * @state role - `status`, with `aria-label="Loading"`
 * @example hbs
 *   <Woven::Spinner />
 * @example hbs
 *   <span class="text-brand"><Woven::Spinner @size="lg" /></span>
 * @since 1.0.0
 */
export default class WovenSpinnerComponent extends Component {
  <template>
    <span class={{this.classes}} role="status" aria-label="Loading" data-test-wu-spinner ...attributes></span>
  </template>

  get classes() {
    const size = SIZE_MAP[this.args.size];
    return size ? `wu-spinner ${size}` : 'wu-spinner';
  }
}
