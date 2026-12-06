import Component from '@glimmer/component';
import { action } from '@ember/object';
import { on } from '@ember/modifier';

/**
 * @component Woven::SidebarLink
 * A sidebar row that runs an action instead of navigating.
 *
 * Renders a `button` with the kit `wu-sidebar-link` look. For route links use a `LinkTo` with
 * `class="wu-sidebar-link"` and `aria-current` instead.
 *
 * @renders wu-sidebar-link, wu-sidebar-label
 * @arg icon {string} - Literal glyph before the label, hidden from assistive technology
 * @arg label {string} - Label in `wu-sidebar-label` when no default block is given
 * @arg active {boolean} [false] - Sets `aria-current="page"`, the kit current-link look
 * @callback onClick (event) - The row was clicked
 * @block default - Label content in `wu-sidebar-label`; wins over `@label`
 * @attribute ...attributes - Lands on the `button` element
 * @state aria-current - `page` while `@active` is set
 * @example hbs
 *   <Woven::SidebarLink @icon="▤" @label="Units" @active={{eq this.active "units"}} @onClick={{fn this.pick "units"}} />
 * @example hbs
 *   <Woven::SidebarLink @icon="▤" @onClick={{this.pick}}>
 *     Units <Woven::Badge @count={{true}} @variant="danger" @value={{3}} />
 *   </Woven::SidebarLink>
 * @since 1.0.0
 */
export default class WovenSidebarLinkComponent extends Component {
  <template>
    {{! A button row for an action; route links are LinkTo with class wu-sidebar-link and aria-current. }}
    <button
      type="button"
      class="wu-sidebar-link"
      aria-current={{if @active "page"}}
      data-test-wu-sidebar-link
      {{on "click" this.onClick}}
      ...attributes
    >
      {{#if @icon}}
        <span aria-hidden="true">{{@icon}}</span>
      {{/if}}
      <span class="wu-sidebar-label">
        {{#if (has-block)}}{{yield}}{{else}}{{@label}}{{/if}}
      </span>
    </button>
  </template>

  @action
  onClick(event) {
    this.args.onClick?.(event);
  }
}
