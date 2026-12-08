import Component from '@glimmer/component';
import { eq } from 'ember-truth-helpers';

// md is the kit default size; xs and xl fall back to core font-size utilities.
const SIZES = Object.freeze({ xs: 'text-xs', sm: 'sm', lg: 'lg', xl: 'text-xl' });
const VARIANTS = Object.freeze({
  brand: 'text-brand',
  secondary: 'text-gray',
  success: 'text-success',
  warning: 'text-warning',
  danger: 'text-danger',
  info: 'text-info',
});
const WEIGHTS = ['normal', 'medium', 'semibold', 'bold'];
const CLAMPS = ['2', '3'];
const TAGS = ['p', 'span'];

/**
 * @component Woven::Text
 * Renders body text with a size, tone, weight and line limit.
 *
 * Renders the kit `wu-text` as a `p`, or a `span` with `@tag="span"`. Sizes sm and lg and the muted
 * tone are kit modifiers, md is the kit default; xs, xl, the role tones, subtle, weights and
 * truncation are core utilities (`text-xs`, `text-brand`, `text-subtle`, `font-bold`, `truncate-2`).
 *
 * @renders wu-text
 * @arg tag {p | span} [p] - Element; unknown values render `p`
 * @arg size {xs | sm | md | lg | xl} [md] - Kit `sm` or `lg`; xs and xl add core `text-xs` and `text-xl`; md and unknown values render the kit default
 * @arg variant {brand | secondary | success | warning | danger | info} - Core role text color utility; secondary adds `text-gray`; unknown values add nothing
 * @arg weight {normal | medium | semibold | bold} - Core `font-{weight}` utility
 * @arg muted {boolean} [false] - Kit `muted` modifier
 * @arg subtle {boolean} [false] - Core `text-subtle` utility, lighter than muted and below 4.5:1, so for non-essential text only (icons, separators, meta)
 * @arg truncate {boolean} [false] - Core `truncate` utility: one line with an ellipsis
 * @arg clamp {2 | 3} - Core `truncate-2` or `truncate-3` utility; a number or a string
 * @arg text {string} - Content when no block is given
 * @block default - Content; replaces `@text`
 * @attribute ...attributes - Lands on the `p` or `span`
 * @example hbs
 *   <Woven::Text @muted={{true}} @text="Last synced 4 minutes ago." />
 * @example hbs
 *   <Woven::Text @tag="span" @size="xs" @text="Inline span" />
 * @example hbs
 *   <Woven::Text @clamp="2" @text={{this.longText}} />
 * @since 1.0.0
 */
export default class WovenTextComponent extends Component {
  <template>
    {{#if (eq this.tag "span")}}
      <span class={{this.classes}} data-test-wu-text ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</span>
    {{else}}
      <p class={{this.classes}} data-test-wu-text ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</p>
    {{/if}}
  </template>

  get classes() {
    const parts = ['wu-text'];
    const size = SIZES[this.args.size];
    const variant = VARIANTS[this.args.variant];

    if (size) {
      parts.push(size);
    }
    if (this.args.muted) {
      parts.push('muted');
    }
    if (this.args.subtle) {
      parts.push('text-subtle');
    }
    if (variant) {
      parts.push(variant);
    }
    if (WEIGHTS.includes(this.args.weight)) {
      parts.push(`font-${this.args.weight}`);
    }
    if (this.args.truncate) {
      parts.push('truncate');
    }
    if (CLAMPS.includes(String(this.args.clamp))) {
      parts.push(`truncate-${this.args.clamp}`);
    }

    return parts.join(' ');
  }

  get tag() {
    return TAGS.includes(this.args.tag) ? this.args.tag : 'p';
  }
}
