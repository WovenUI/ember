import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';

/**
 * @component Woven::Accordion
 * Shows a stack of collapsible panels, one per item, built on native `details` and `summary`.
 *
 * Open state starts from `@defaultExpanded` and is then kept internally, synced from the native
 * `toggle` event. Without `@multiple`, opening a panel closes the others. A disabled item keeps
 * its panel closed and is taken out of the tab order.
 *
 * @renders wu-accordion, wu-accordion-item
 * @arg items {array} [[]] - Objects with `id`, `title`, `content` and optional `disabled`; each renders a `wu-accordion-item` element
 * @arg multiple {boolean} [false] - Allows several panels open at once; otherwise opening one closes the rest
 * @arg defaultExpanded {string | array} - Item id, or ids, open on first render; read once, internal state after that
 * @arg animated {boolean} [true] - Kit `animated` modifier; `false` opens and closes instantly
 * @block default - Panel content, yielded the item with an added `expanded` flag; replaces `item.content`
 * @attribute ...attributes - Lands on the `wu-accordion` element
 * @state aria-disabled - Set to `true` on the trigger of a disabled item, together with `tabindex="-1"`; clicks do not toggle it
 * @example hbs
 *   <Woven::Accordion @items={{this.accordionItems}} />
 * @example hbs
 *   <Woven::Accordion @items={{this.accordionItems}} @multiple={{true}} @defaultExpanded={{array "unit-details" "check-schedule"}} />
 * @example hbs
 *   <Woven::Accordion @items={{this.accordionItems}} as |entry|>
 *     <Woven::Text @size="sm" @text={{entry.content}} />
 *   </Woven::Accordion>
 * @since 1.0.0
 */
export default class WovenAccordionComponent extends Component {
  <template>
    {{! Block param is `entry`, avoiding a shadowing risk with `item`. }}
    <div class={{this.classes}} data-test-wu-accordion ...attributes>
      {{#each this.items key="id" as |entry|}}
        <details
          class="wu-accordion-item"
          open={{entry.expanded}}
          data-test-wu-accordion-item={{entry.id}}
          {{on "toggle" (fn this.onToggle entry)}}
        >
          <summary
            class="wu-accordion-trigger"
            aria-disabled={{if entry.disabled "true"}}
            tabindex={{if entry.disabled "-1"}}
            data-test-wu-accordion-trigger={{entry.id}}
            {{on "click" (fn this.preventDisabledToggle entry)}}
          >
            {{entry.title}}
          </summary>
          <div class="wu-accordion-body" data-test-wu-accordion-panel={{entry.id}}>
            {{#if (has-block)}}
              {{yield entry}}
            {{else}}
              {{entry.content}}
            {{/if}}
          </div>
        </details>
      {{/each}}
    </div>
  </template>

  @tracked expandedIds = this.initialExpandedIds;

  get initialExpandedIds() {
    const defaultExpanded = this.args.defaultExpanded;
    if (Array.isArray(defaultExpanded)) {
      return defaultExpanded;
    }
    if (defaultExpanded !== undefined && defaultExpanded !== null) {
      return [defaultExpanded];
    }
    return [];
  }

  get classes() {
    return this.args.animated === false
      ? 'wu-accordion'
      : 'wu-accordion animated';
  }

  get items() {
    return (this.args.items || []).map((item) => ({
      ...item,
      expanded: this.expandedIds.includes(item.id),
    }));
  }

  @action
  preventDisabledToggle(item, event) {
    if (item.disabled) {
      event.preventDefault();
    }
  }

  // Syncs state from the native toggle; no-op when the DOM already matches, so programmatic closes do not loop.
  @action
  onToggle(item, event) {
    const open = event.target.open;
    const isExpanded = this.expandedIds.includes(item.id);
    if (open === isExpanded) {
      return;
    }
    if (!open) {
      this.expandedIds = this.expandedIds.filter((id) => id !== item.id);
    } else if (this.args.multiple) {
      this.expandedIds = [...this.expandedIds, item.id];
    } else {
      this.expandedIds = [item.id];
    }
  }
}
