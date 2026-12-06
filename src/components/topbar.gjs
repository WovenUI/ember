import Component from '@glimmer/component';
import { action } from '@ember/object';
import { on } from '@ember/modifier';

/**
 * @component Woven::Topbar
 * The application header: navigation toggle, brand, search, actions and the signed-in user.
 *
 * Renders the kit `wu-topbar` as a `header`. Passing `@onToggle` adds a kit `wu-btn` icon button,
 * labeled "Toggle navigation" and hidden from `md` up, where the sidebar is no longer off-canvas.
 * The end group `wu-topbar-end` always renders; a user block or `@userName` adds a vertical kit
 * `wu-divider` before the user part.
 *
 * @renders wu-topbar, wu-topbar-brand, wu-topbar-end, wu-btn, wu-divider
 * @arg sticky {boolean} [false] - Kit `pinned` modifier: sticks to the top of the scroll container
 * @arg brand {string} - Brand text in `wu-topbar-brand` when no brand block is given
 * @arg userName {string} - Renders the user part at the end when no user block is given
 * @arg userRole {string} - Second, muted line of the user part; needs `@userName`
 * @callback onToggle () - Passing it renders the navigation toggle, shown below `md`, which calls it
 * @block brand - Content of `wu-topbar-brand`, after the toggle
 * @block search - Rendered unwrapped between the brand and the end group
 * @block actions - Controls at the start of `wu-topbar-end`
 * @block user - Replaces the user name and role, after a divider in the end group
 * @attribute ...attributes - Lands on the `wu-topbar` header
 * @example hbs
 *   <Woven::Topbar @onToggle={{this.toggleSidebar}} @userName="Jane Doe" @userRole="Admin">
 *     <:brand>
 *       <span class="wu-title sm">UI Kit</span>
 *     </:brand>
 *     <:actions>
 *       <Woven::Button @size="xs" @text="Action" />
 *     </:actions>
 *   </Woven::Topbar>
 * @example hbs
 *   <Woven::Topbar @brand="Acme">
 *     <:search>
 *       <Woven::Input @size="sm" @placeholder="Search" aria-label="Search" />
 *     </:search>
 *   </Woven::Topbar>
 * @example hbs
 *   <Woven::Topbar @sticky={{true}} @onToggle={{this.toggleSidebar}} @userName="Jane Doe" @userRole="Admin" />
 * @since 1.0.0
 */
export default class WovenTopbarComponent extends Component {
  <template>
    {{! The toggle shows below md only, where the sidebar is off-canvas. }}
    <header class={{if @sticky "wu-topbar pinned" "wu-topbar"}} data-test-wu-topbar ...attributes>
      {{#if @onToggle}}
        <button
          type="button"
          class="wu-btn quiet icon hidden@md"
          aria-label="Toggle navigation"
          data-test-wu-topbar-toggle
          {{on "click" this.toggle}}
        >☰</button>
      {{/if}}

      {{#if (has-block "brand")}}
        <div class="wu-topbar-brand">{{yield to="brand"}}</div>
      {{else if @brand}}
        <span class="wu-topbar-brand">{{@brand}}</span>
      {{/if}}

      {{yield to="search"}}

      <div class="wu-topbar-end">
        {{yield to="actions"}}

        {{#if (has-block "user")}}
          <hr class="wu-divider" aria-orientation="vertical" />
          <div class="flex x-center gap-2">{{yield to="user"}}</div>
        {{else if @userName}}
          <hr class="wu-divider" aria-orientation="vertical" />
          <span class="flex col">
            <span class="text-sm">{{@userName}}</span>
            {{#if @userRole}}
              <span class="text-sm text-muted">{{@userRole}}</span>
            {{/if}}
          </span>
        {{/if}}
      </div>
    </header>
  </template>

  @action
  toggle() {
    this.args.onToggle?.();
  }
}
