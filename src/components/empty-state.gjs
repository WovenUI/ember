import Component from '@glimmer/component';

// The kit has sm only (lg renders the default) and no fill modifier; bordered maps to dashed.
/**
 * @component Woven::EmptyState
 * Fills an empty list, table or panel with an icon, a title, a short explanation and actions.
 *
 * The icon slot is `aria-hidden`; the title and description render as paragraphs only when given.
 *
 * @renders wu-empty-state
 * @arg icon {string} - Glyph in the `wu-empty-state-icon` slot when no `icon` block is given
 * @arg title {string} - `wu-empty-state-title` paragraph
 * @arg description {string} - `wu-empty-state-text` paragraph
 * @arg size {sm | xs} - Kit `sm`, the compact size; xs renders sm, other values render the default
 * @arg bordered {boolean} [false] - Kit `dashed` modifier: dashed border and radius
 * @block icon - Custom icon content in the `aria-hidden` icon slot; wins over `@icon`
 * @block actions - Buttons in the `wu-empty-state-actions` row
 * @attribute ...attributes - Lands on the `wu-empty-state` element
 * @example hbs
 *   <Woven::EmptyState @icon="🏢" @title="No properties yet" @description="Add your first property to start tracking units." />
 * @example hbs
 *   <Woven::EmptyState @icon="🏢" @title="No properties yet">
 *     <:actions>
 *       <Woven::Button @variant="brand" @size="sm" @text="Add Property" />
 *     </:actions>
 *   </Woven::EmptyState>
 * @example hbs
 *   <Woven::EmptyState @title="Nothing to review" @description="Documents you upload will appear here.">
 *     <:icon><Woven::Icon @icon="tray" /></:icon>
 *   </Woven::EmptyState>
 * @example hbs
 *   <Woven::EmptyState @icon="🔍" @size="sm" @bordered={{true}} @title="No results" />
 * @since 1.0.0
 */
export default class WovenEmptyStateComponent extends Component {
  <template>
    <div class={{this.classes}} data-test-wu-empty-state ...attributes>
      {{#if (has-block "icon")}}
        <span class="wu-empty-state-icon" aria-hidden="true" data-test-wu-empty-state-icon>
          {{yield to="icon"}}
        </span>
      {{else if @icon}}
        <span class="wu-empty-state-icon" aria-hidden="true" data-test-wu-empty-state-icon>
          {{@icon}}
        </span>
      {{/if}}

      {{#if @title}}
        <p class="wu-empty-state-title" data-test-wu-empty-state-title>{{@title}}</p>
      {{/if}}

      {{#if @description}}
        <p class="wu-empty-state-text" data-test-wu-empty-state-description>{{@description}}</p>
      {{/if}}

      {{#if (has-block "actions")}}
        <div class="wu-empty-state-actions" data-test-wu-empty-state-actions>
          {{yield to="actions"}}
        </div>
      {{/if}}
    </div>
  </template>

  get classes() {
    const parts = ['wu-empty-state'];

    if (this.args.size === 'sm' || this.args.size === 'xs') {
      parts.push('sm');
    }
    if (this.args.bordered) {
      parts.push('dashed');
    }

    return parts.join(' ');
  }
}
