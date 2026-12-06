import Component from '@glimmer/component';

// compact has no CSS kit equivalent.
/**
 * @component Woven::DescList
 * Shows term and description pairs in a native description list.
 *
 * Each item renders as a `div` holding one `dt` and one `dd`. The kit layout modifiers without an
 * argument go through `class`: `divided` (lines between pairs), `bordered` (table look) and
 * `columns` (several pairs per row).
 *
 * @renders wu-desc-list
 * @arg items {array} [[]] - Objects with `term` and `description`; ignored when a block is given
 * @arg horizontal {boolean} [false] - Kit `horizontal` modifier: terms in a column beside their descriptions
 * @block default - Custom `div` elements with `dt` and `dd` children; replaces `@items` rendering
 * @attribute ...attributes - Lands on the `wu-desc-list` element
 * @example hbs
 *   <Woven::DescList @items={{this.leaseDescItems}} />
 * @example hbs
 *   <Woven::DescList @items={{this.leaseDescItems}} @horizontal={{true}} class="bordered" />
 * @example hbs
 *   <Woven::DescList @horizontal={{true}} class="divided">
 *     <div>
 *       <dt>Status</dt>
 *       <dd><Woven::Tag @variant="success" @text="Active" /></dd>
 *     </div>
 *   </Woven::DescList>
 * @since 1.0.0
 */
export default class WovenDescListComponent extends Component {
  <template>
    <dl class={{this.classes}} data-test-wu-desc-list ...attributes>
      {{#if (has-block)}}
        {{yield}}
      {{else}}
        {{#each this.normalizedItems key="key" as |entry|}}
          <div data-test-wu-desc-list-group>
            <dt data-test-wu-desc-list-term>{{entry.term}}</dt>
            <dd data-test-wu-desc-list-description>{{entry.description}}</dd>
          </div>
        {{/each}}
      {{/if}}
    </dl>
  </template>

  get classes() {
    return this.args.horizontal ? 'wu-desc-list horizontal' : 'wu-desc-list';
  }

  get normalizedItems() {
    const items = this.args.items;
    if (!Array.isArray(items)) {
      return [];
    }
    return items.map((entry, index) => ({
      key: index,
      term: entry.term,
      description: entry.description,
    }));
  }
}
