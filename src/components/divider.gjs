import Component from '@glimmer/component';

// labelPosition has no CSS kit equivalent; the label always sits centered.
/**
 * @component Woven::Divider
 * Separates content with a horizontal or vertical rule, optionally with a centered label.
 *
 * Without a label or block it renders an `hr`. With `@label` or a default block it renders a
 * `div` holding the label in a `span` between two lines; the label always sits centered. The
 * template keeps no whitespace inside the element, because the kit keys on `:empty`.
 *
 * @renders wu-divider
 * @arg label {string} - Centered text between two lines when no default block is given; renders a `div` instead of an `hr`
 * @arg dashed {boolean} [false] - Kit `dashed` modifier, also on the lines beside a label
 * @arg vertical {boolean} [false] - Sets `aria-orientation="vertical"` on the `hr`; the kit stretches it to the row height. Ignored on a labeled divider
 * @block default - Label content; wins over `@label`
 * @attribute ...attributes - Lands on the `hr`, or on the labeled `div`
 * @state aria-orientation - `vertical` on the `hr` while `@vertical` is set
 * @example hbs
 *   <Woven::Divider />
 * @example hbs
 *   <Woven::Divider @label="OR" @dashed={{true}} />
 * @example hbs
 *   <Woven::Divider><Woven::Icon @icon="clock" /> Earlier today</Woven::Divider>
 * @example hbs
 *   <span class="wu-text sm">Start</span>
 *   <Woven::Divider @vertical={{true}} />
 *   <span class="wu-text sm">End</span>
 * @since 1.0.0
 */
export default class WovenDividerComponent extends Component {
  <template>
    {{! No whitespace inside: the kit keys on :empty. }}
    {{#if (has-block)}}
      <div class={{this.classes}} data-test-wu-divider ...attributes><span data-test-wu-divider-label>{{yield}}</span></div>
    {{else if @label}}
      <div class={{this.classes}} data-test-wu-divider ...attributes><span data-test-wu-divider-label>{{@label}}</span></div>
    {{else}}
      <hr
        class={{this.classes}}
        aria-orientation={{if @vertical "vertical"}}
        data-test-wu-divider
        ...attributes
      />
    {{/if}}
  </template>

  get classes() {
    return this.args.dashed ? 'wu-divider dashed' : 'wu-divider';
  }
}
