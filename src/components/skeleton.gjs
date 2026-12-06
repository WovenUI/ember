import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';

// title folds into text and rect into the default block; the kit has text and circle only.
const SHAPES = { text: 'text', title: 'text', circle: 'circle' };
const WIDTHS = { 25: '25%', 50: '50%', 75: '75%', full: '100%' };

/**
 * @component Woven::Skeleton
 * A loading placeholder in the shape of the content to come.
 *
 * Every skeleton is animated and hidden from assistive technology. With `@lines` above 1 it renders
 * that many kit text lines in a group, and the kit shortens the last line.
 *
 * @renders wu-skeleton
 * @arg shape {text | title | circle | rect} - Kit `text` or `circle`; title renders `text`, rect and no value render the kit default block
 * @arg width {25 | 50 | 75 | full} - Sets `--wu-skeleton--Width` as a percentage; ignored when `@lines` is above 1
 * @arg lines {number} - Above 1 renders that many text lines in an `aria-hidden` group
 * @attribute ...attributes - Lands on the skeleton, or on the group with `@lines` above 1
 * @state aria-hidden - `true` on the skeleton or the group
 * @example hbs
 *   <Woven::Skeleton @shape="text" @width="50" />
 * @example hbs
 *   <Woven::Skeleton @lines={{3}} />
 * @example hbs
 *   <Woven::Skeleton @shape="circle" />
 * @since 1.0.0
 */
export default class WovenSkeletonComponent extends Component {
  <template>
    {{#if this.hasMultipleLines}}
      <div aria-hidden="true" data-test-wu-skeleton-group ...attributes>
        {{#each this.lineItems as |entry|}}
          <div class="wu-skeleton text animated" data-test-wu-skeleton></div>
        {{/each}}
      </div>
    {{else}}
      <div
        class={{this.classes}}
        style={{this.style}}
        aria-hidden="true"
        data-test-wu-skeleton
        ...attributes
      ></div>
    {{/if}}
  </template>

  get classes() {
    const shape = SHAPES[this.args.shape];
    return shape ? `wu-skeleton ${shape} animated` : 'wu-skeleton animated';
  }

  get style() {
    const width = WIDTHS[String(this.args.width)];
    return width ? htmlSafe(`--wu-skeleton--Width: ${width}`) : undefined;
  }

  get hasMultipleLines() {
    return Number(this.args.lines) > 1;
  }

  get lineItems() {
    const count = Number(this.args.lines) || 0;
    return Array.from({ length: count }, (_, index) => index);
  }
}
