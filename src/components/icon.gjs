import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';

const DIRECTIONAL = /(^|-)(left|right)(-|$)/;

// @icon (name), @size (default "1em"), @color (default "currentColor"), @flip (mirror in RTL).
/**
 * @component Woven::Icon
 * Renders a Phosphor icon by name.
 *
 * Renders `<i class="ph ph-{name}">` with `role="img"` and the icon name as `aria-label`; the
 * Phosphor icon font must be loaded by the app. Size and color are written inline. Icons whose
 * name contains a `left` or `right` segment point along the reading direction and get the
 * `flip-rtl` utility (from `styles/utilities.scss`), which mirrors them under `dir="rtl"`. Pass
 * `aria-hidden="true"` for a decorative icon next to visible text, or your own `aria-label`.
 *
 * @arg icon {string} - Phosphor icon name, rendered as `ph-{name}` and used as the default `aria-label`
 * @arg size {string} [1em] - Inline `font-size` of the glyph
 * @arg color {string} [currentColor] - Inline `color` of the glyph
 * @arg flip {boolean} - Overrides the automatic right to left mirror; names with a `left` or `right` segment mirror when not passed
 * @attribute ...attributes - Lands on the `i`; an `aria-label` or `aria-hidden` passed here wins
 * @example hbs
 *   <Woven::Icon @icon="arrow-right" />
 * @example hbs
 *   <Woven::Icon @icon="arrow-right" @flip={{false}} />
 * @example hbs
 *   <Woven::Icon @icon="house" @size="24px" @color="var(--wu-brand)" aria-hidden="true" />
 * @since 1.0.0
 */
export default class WovenIconComponent extends Component {
  <template>
    <i
      class={{this.classes}}
      style={{this.style}}
      role="img"
      aria-label={{@icon}}
      data-test-wu-icon
      ...attributes
    ></i>
  </template>

  get size() {
    return this.args.size || '1em';
  }

  get color() {
    return this.args.color || 'currentColor';
  }

  get style() {
    return htmlSafe(`font-size: ${this.size}; color: ${this.color};`);
  }

  // Icons named left/right point along the reading direction; `@flip` overrides.
  get flips() {
    return this.args.flip ?? DIRECTIONAL.test(this.args.icon ?? '');
  }

  get classes() {
    const base = `ph ph-${this.args.icon}`;
    return this.flips ? `${base} flip-rtl` : base;
  }
}
