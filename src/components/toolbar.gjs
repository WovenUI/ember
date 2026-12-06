import Component from '@glimmer/component';

/**
 * @component Woven::Toolbar
 * Lays out a row of controls with groups, separators and an end group.
 *
 * Renders the kit `wu-toolbar`. Its parts are plain markup in the block: `wu-toolbar-group` for
 * controls that stay together, a `span.wu-toolbar-separator` with `aria-hidden="true"` between
 * groups, and `wu-toolbar-end` to push itself and what follows to the end.
 *
 * @renders wu-toolbar
 * @arg bordered {boolean} [false] - Kit `boxed` modifier: border, padding and the alternate background
 * @arg size {sm} - Kit `sm` modifier, the smaller gap; other values add nothing
 * @block default - The controls and the kit toolbar parts
 * @attribute ...attributes - Lands on the `wu-toolbar` element
 * @example hbs
 *   <Woven::Toolbar>
 *     <div class="wu-toolbar-group">
 *       <Woven::Button @size="sm" @text="All Units" />
 *       <Woven::Button @variant="ghost" @size="sm" @text="Occupied" />
 *     </div>
 *     <div class="wu-toolbar-end">
 *       <Woven::Button @variant="brand" @size="sm" @text="Add Unit" />
 *     </div>
 *   </Woven::Toolbar>
 * @example hbs
 *   <Woven::Toolbar @bordered={{true}} @size="sm">
 *     <Woven::Button @variant="ghost" @size="sm" @text="Vacant" />
 *     <span class="wu-toolbar-separator" aria-hidden="true"></span>
 *     <Woven::Button @variant="ghost" @size="sm" @text="Export" />
 *   </Woven::Toolbar>
 * @since 1.0.0
 */
export default class WovenToolbarComponent extends Component {
  <template>
    {{! Groups, separators and the end group are the kit parts wu-toolbar-group, wu-toolbar-separator and wu-toolbar-end. }}
    <div class={{this.classes}} data-test-wu-toolbar ...attributes>
      {{yield}}
    </div>
  </template>

  get classes() {
    const parts = ['wu-toolbar'];
    if (this.args.bordered) {
      parts.push('boxed');
    }
    if (this.args.size === 'sm') {
      parts.push('sm');
    }
    return parts.join(' ');
  }
}
