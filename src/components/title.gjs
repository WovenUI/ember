import Component from '@glimmer/component';
import { eq } from 'ember-truth-helpers';

// Kit sizes by rendered font size: sm lg, default xl, lg 2xl, xl 3xl; unset renders 2xl.
const SIZES = {
  xs: 'sm',
  sm: 'sm',
  md: 'sm',
  lg: 'sm',
  xl: null,
  '2xl': 'lg',
  '3xl': 'xl',
};
const WEIGHTS = ['normal', 'medium', 'semibold', 'bold'];
const TAGS = ['h1', 'h2', 'h3', 'h4', 'h5', 'h6'];

/**
 * @component Woven::Title
 * Renders a heading whose level and visual size are chosen apart.
 *
 * Renders the kit `wu-title` as an `h1` to `h6`, `h2` by default. Pick the level from the document
 * outline and the size from `@size`, named by rendered font size.
 *
 * @renders wu-title
 * @arg tag {h1 | h2 | h3 | h4 | h5 | h6} [h2] - Heading element; unknown values render `h2`
 * @arg size {xs | sm | md | lg | xl | 2xl | 3xl} - Kit size by rendered font size: xs, sm, md and lg render kit `sm`; xl the kit default; 2xl kit `lg`; 3xl kit `xl`; omitted or unknown renders kit `lg`
 * @arg weight {normal | medium | semibold | bold} - Core `font-{weight}` utility
 * @arg truncate {boolean} [false] - Core `truncate` utility: one line with an ellipsis
 * @arg text {string} - Content when no block is given
 * @block default - Content; replaces `@text`
 * @attribute ...attributes - Lands on the heading element
 * @example hbs
 *   <Woven::Title @tag="h1" @size="xl" @text="An h1 at the xl size" />
 * @example hbs
 *   <Woven::Title @size="xl" @weight="semibold" @text="Riverside Tower" />
 * @example hbs
 *   <Woven::Title @size="sm" @tag="h5"><Woven::Icon @icon="buildings" /> Block content</Woven::Title>
 * @since 1.0.0
 */
export default class WovenTitleComponent extends Component {
  <template>
    {{! Dynamic tag via branches, not dynamic component invocation. }}
    {{#if (eq this.tag "h1")}}
      <h1 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h1>
    {{else if (eq this.tag "h3")}}
      <h3 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h3>
    {{else if (eq this.tag "h4")}}
      <h4 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h4>
    {{else if (eq this.tag "h5")}}
      <h5 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h5>
    {{else if (eq this.tag "h6")}}
      <h6 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h6>
    {{else}}
      <h2 class={{this.classes}} data-test-wu-title ...attributes>{{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}</h2>
    {{/if}}
  </template>

  get classes() {
    const parts = ['wu-title'];
    const size = Object.hasOwn(SIZES, this.args.size)
      ? SIZES[this.args.size]
      : 'lg';

    if (size) {
      parts.push(size);
    }
    if (WEIGHTS.includes(this.args.weight)) {
      parts.push(`font-${this.args.weight}`);
    }
    if (this.args.truncate) {
      parts.push('truncate');
    }

    return parts.join(' ');
  }

  get tag() {
    return TAGS.includes(this.args.tag) ? this.args.tag : 'h2';
  }
}
