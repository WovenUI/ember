import Component from '@glimmer/component';
import { action } from '@ember/object';
import { tracked } from '@glimmer/tracking';
import dialogModifier from '../modifiers/dialog.js';

// Must match the kit md breakpoint, where the topbar menu button appears.
const NARROW_QUERY = '(max-width: 767.98px)';

/**
 * @component Woven::Sidebar
 * The main navigation column, with a brand header, navigation content and a footer.
 *
 * Renders a `nav`. With `@dismissible`, below the kit `md` breakpoint it renders inside a
 * `wu-drawer` dialog from the inline start, with focus trap, Escape and backdrop close; `@open`
 * opens it. Navigation content uses the kit parts directly (`wu-sidebar-section`,
 * `wu-sidebar-heading`, `wu-sidebar-list`, `wu-sidebar-link`) or `Woven::SidebarLink`.
 *
 * @renders wu-sidebar, wu-sidebar-header, wu-sidebar-footer, wu-drawer, wu-title
 * @arg collapsed {boolean} [false] - Kit `collapsed` modifier: an icon rail
 * @arg pinned {boolean} [false] - Kit `pinned` modifier: sticks beside scrolling content and scrolls on its own
 * @arg animated {boolean} [false] - Kit `animated` modifier: animates the width when motion is allowed
 * @arg dismissible {boolean} [false] - Below `md` renders the sidebar in a `wu-drawer` dialog
 * @arg open {boolean} [false] - With `@dismissible`, below `md`: opens the drawer dialog
 * @arg label {string} [Main] - `aria-label` of the nav, and of the drawer dialog
 * @arg brandTitle {string} - Header title when no `brand` block is given
 * @arg brandSubtitle {string} - Muted second header line under `@brandTitle`
 * @callback onDismiss () - Escape pressed or backdrop clicked while the drawer is open; set `@open` to false in response
 * @block brand - Content of `wu-sidebar-header`; replaces the brand title and subtitle
 * @block default - Navigation content; write an explicit `<:default>` when another named block is used
 * @block footer - Content of `wu-sidebar-footer`, pushed to the bottom
 * @attribute ...attributes - Lands on the `nav` element in both modes
 * @example hbs
 *   <Woven::Sidebar @pinned={{true}} @brandTitle="WovenUI" @brandSubtitle="Ember kit">
 *     <ul class="wu-sidebar-list">
 *       <li><LinkTo @route="button" class="wu-sidebar-link"><span class="wu-sidebar-label">Button</span></LinkTo></li>
 *     </ul>
 *   </Woven::Sidebar>
 * @example hbs
 *   <Woven::Sidebar @open={{this.open}} @dismissible={{true}} @onDismiss={{this.close}} @brandTitle="WovenUI">
 *     <:default>...</:default>
 *     <:footer>12 pages</:footer>
 *   </Woven::Sidebar>
 * @since 1.0.0
 */
export default class WovenSidebarComponent extends Component {
  <template>
    {{! @dismissible renders the sidebar in a wu-drawer dialog below md: focus trap, Esc and backdrop close. }}
    {{#if this.asDrawer}}
      <dialog
        class="wu-drawer inline-start sm animated"
        aria-label={{if @label @label "Main"}}
        data-test-wu-sidebar-drawer
        {{dialogModifier (if @open true false) onClose=this.dismiss}}
      >
        <nav
          class={{this.classes}}
          aria-label={{if @label @label "Main"}}
          data-test-wu-sidebar
          ...attributes
        >
          {{#if (has-block "brand")}}
            <div class="wu-sidebar-header">{{yield to="brand"}}</div>
          {{else if @brandTitle}}
            <div class="wu-sidebar-header">
              <span class="flex col">
                <span class="wu-title sm">{{@brandTitle}}</span>
                {{#if @brandSubtitle}}
                  <span class="text-sm text-muted">{{@brandSubtitle}}</span>
                {{/if}}
              </span>
            </div>
          {{/if}}

          {{yield}}

          {{#if (has-block "footer")}}
            <div class="wu-sidebar-footer">{{yield to="footer"}}</div>
          {{/if}}
        </nav>
        <div class="wu-layer"></div>
      </dialog>
    {{else}}
      <nav
        class={{this.classes}}
        aria-label={{if @label @label "Main"}}
        data-test-wu-sidebar
        ...attributes
      >
        {{#if (has-block "brand")}}
          <div class="wu-sidebar-header">{{yield to="brand"}}</div>
        {{else if @brandTitle}}
          <div class="wu-sidebar-header">
            <span class="flex col">
              <span class="wu-title sm">{{@brandTitle}}</span>
              {{#if @brandSubtitle}}
                <span class="text-sm text-muted">{{@brandSubtitle}}</span>
              {{/if}}
            </span>
          </div>
        {{/if}}

        {{yield}}

        {{#if (has-block "footer")}}
          <div class="wu-sidebar-footer">{{yield to="footer"}}</div>
        {{/if}}
      </nav>
    {{/if}}
  </template>

  @tracked isNarrow = false;

  media = null;

  constructor() {
    super(...arguments);
    if (typeof window !== 'undefined' && window.matchMedia) {
      this.media = window.matchMedia(NARROW_QUERY);
      this.isNarrow = this.media.matches;
      this.media.addEventListener('change', this.onMediaChange);
    }
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.media?.removeEventListener('change', this.onMediaChange);
  }

  onMediaChange = (event) => {
    this.isNarrow = event.matches;
  };

  get asDrawer() {
    return Boolean(this.args.dismissible) && this.isNarrow;
  }

  @action
  dismiss() {
    this.args.onDismiss?.();
  }

  get classes() {
    const parts = ['wu-sidebar'];
    if (this.args.collapsed) {
      parts.push('collapsed');
    }
    if (this.args.pinned) {
      parts.push('pinned');
    }
    if (this.args.animated) {
      parts.push('animated');
    }
    return parts.join(' ');
  }
}
