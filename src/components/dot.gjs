import Component from '@glimmer/component';
import { VARIANTS } from './-constants.js';

/**
 * @component Woven::Dot
 * Marks a status with a small colored dot.
 *
 * Renders an empty `span` with no role. The kit draws a distinct shape per role, so color is not
 * the only signal; still pair the dot with visible text and pass `aria-hidden="true"`.
 *
 * @renders wu-dot
 * @arg variant {brand | success | warning | danger | info} - Kit role modifier of the same name; secondary and unknown values render the neutral dot
 * @arg pulse {boolean} [false] - Kit `animated` modifier: a fading ring for live status, only when the user allows motion
 * @attribute ...attributes - Lands on the `span`
 * @example hbs
 *   <Woven::Dot @variant="success" aria-hidden="true" /> Online
 * @example hbs
 *   <Woven::Dot @variant="danger" @pulse={{true}} />
 * @since 1.0.0
 */
export default class WovenDotComponent extends Component {
  <template>
    <span class={{this.classes}} data-test-wu-dot ...attributes></span>
  </template>

  get classes() {
    const parts = ['wu-dot'];

    if (VARIANTS.includes(this.args.variant)) {
      parts.push(this.args.variant);
    }
    if (this.args.pulse) {
      parts.push('animated');
    }

    return parts.join(' ');
  }
}
