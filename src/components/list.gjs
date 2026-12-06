import Component from '@glimmer/component';

// plain, inline and bordered have no CSS kit equivalent; ordered only picks the ol element.
/**
 * @component Woven::List
 * Renders a list of short rows from strings, labeled items or your own list items.
 *
 * Renders a `ul`, or an `ol` with `@ordered`; both carry `role="list"` and no markers. Each item
 * of `@items` becomes a `wu-list-item` with a `wu-list-title` and an optional `aria-hidden` icon.
 * A default block replaces the generated items. For a row with main content and trailing actions
 * use `Woven::ListItem`. Kit modifiers without an argument, such as `divided`, go in `class`.
 *
 * @renders wu-list, wu-list-item, wu-list-body, wu-list-title
 * @arg items {array} [[]] - Strings, or objects with `label` and an optional `icon`; ignored when a default block is given
 * @arg ordered {boolean} [false] - Renders an `ol` instead of a `ul`
 * @arg compact {boolean} [false] - Kit `sm` modifier: tighter row padding
 * @block default - Your own `li` elements with the kit `wu-list-item`, `wu-list-body`, `wu-list-title` and `wu-list-text` parts; replaces `@items`
 * @attribute ...attributes - Lands on the `ul` or `ol`
 * @example hbs
 *   <Woven::List @items={{this.units}} />
 * @example hbs
 *   <Woven::List @items={{this.amenities}} @ordered={{true}} @compact={{true}} class="divided" />
 * @example hbs
 *   <Woven::List class="divided">
 *     <li class="wu-list-item">
 *       <div class="wu-list-body">
 *         <p class="wu-list-title">March rent</p>
 *         <p class="wu-list-text">Unit 1204, $8,500</p>
 *       </div>
 *       <Woven::Tag @variant="success" @text="Paid" />
 *     </li>
 *   </Woven::List>
 * @since 1.0.0
 */
export default class WovenListComponent extends Component {
  <template>
    {{#if @ordered}}
      <ol class={{this.classes}} role="list" data-test-wu-list ...attributes>
        {{#if (has-block)}}
          {{yield}}
        {{else}}
          {{#each this.normalizedItems key="key" as |entry|}}
            <li class="wu-list-item" data-test-wu-list-item>
              {{#if entry.icon}}
                <span aria-hidden="true">{{entry.icon}}</span>
              {{/if}}
              <div class="wu-list-body">
                <span class="wu-list-title">{{entry.label}}</span>
              </div>
            </li>
          {{/each}}
        {{/if}}
      </ol>
    {{else}}
      <ul class={{this.classes}} role="list" data-test-wu-list ...attributes>
        {{#if (has-block)}}
          {{yield}}
        {{else}}
          {{#each this.normalizedItems key="key" as |entry|}}
            <li class="wu-list-item" data-test-wu-list-item>
              {{#if entry.icon}}
                <span aria-hidden="true">{{entry.icon}}</span>
              {{/if}}
              <div class="wu-list-body">
                <span class="wu-list-title">{{entry.label}}</span>
              </div>
            </li>
          {{/each}}
        {{/if}}
      </ul>
    {{/if}}
  </template>

  get classes() {
    return this.args.compact ? 'wu-list sm' : 'wu-list';
  }

  get normalizedItems() {
    const items = this.args.items;
    if (!Array.isArray(items)) {
      return [];
    }
    return items.map((entry, index) => {
      if (typeof entry === 'string') {
        return { key: index, label: entry, icon: null };
      }
      return { key: index, label: entry.label, icon: entry.icon || null };
    });
  }
}
