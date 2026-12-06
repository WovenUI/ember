import Component from '@glimmer/component';
import { action } from '@ember/object';
import Button, { VARIANT_CLASSES } from './button.gjs';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import Dropdown from './dropdown.gjs';

const MENU_KEYS = ['Enter', ' ', 'Spacebar', 'ArrowDown', 'ArrowUp'];

// A primary action joined to a caret that opens a menu of related actions (kit wu-btn-group + wu-btn caret).
// The whole group is the Dropdown root so the menu anchors under it; the primary stops the keys the root
// would otherwise read as "open the menu", so Enter and Space on it stay a plain click.
/**
 * @component Woven::SplitButton
 * One primary action joined to a caret that opens a menu of related actions.
 *
 * Renders a `Woven::Dropdown` root with the kit `wu-btn-group` class, holding a `Woven::Button` for
 * the primary action and a `wu-btn caret` button for the menu, which opens end-aligned under the
 * group. Enter and Space on the primary stay a plain click and never open the menu. Give each menu
 * item `wu-dropdown-item` and `role="menuitem"`, wrapped in a `role="group"`.
 *
 * @renders wu-btn-group, wu-btn, wu-dropdown
 * @arg label {string} - Primary label when no default block is given
 * @arg variant {brand | danger | secondary | subtle | ghost | link} [subtle] - Applied to both halves, as on `Woven::Button`
 * @arg size {xs | sm | md | lg | xl} [md] - Applied to both halves; xs renders `sm`, xl renders `lg`
 * @arg icon {string} - Icon of the primary button, as on `Woven::Button`
 * @arg menuLabel {string} [More actions] - `aria-label` of the caret button
 * @arg disabled {boolean} [false] - Disables the primary, the caret and the menu
 * @arg primaryDisabled {boolean} [false] - Disables the primary only; the caret and its menu stay usable
 * @callback onClick (event) - Primary button clicked; passed to `Woven::Button`, so not called while disabled
 * @block default - Primary label content; wins over `@label`
 * @block menu - Menu items; yields `close`
 * @attribute ...attributes - Lands on the `wu-btn-group` root
 * @state aria-expanded - On the caret: `true` while the menu is open, else `false`, with `aria-haspopup="menu"`
 * @example hbs
 *   <Woven::SplitButton @label="Import" @icon="upload-simple" @menuLabel="Import and export" @onClick={{this.import}}>
 *     <:menu as |close|>
 *       <div role="group" aria-label="Import and export">
 *         <button type="button" class="wu-dropdown-item" role="menuitem" tabindex="-1" {{on "click" (fn this.export close)}}>Export CSV</button>
 *       </div>
 *     </:menu>
 *   </Woven::SplitButton>
 * @example hbs
 *   <Woven::SplitButton @variant="brand" @label="Save" @primaryDisabled={{this.saving}} @onClick={{this.save}}>
 *     <:menu as |close|>...</:menu>
 *   </Woven::SplitButton>
 * @since 1.0.0
 */
export default class WovenSplitButtonComponent extends Component {
  <template>
    {{! Primary action plus a caret-only button that opens a menu. The menu block gets `close`; wrap the items in a role="group". }}
    <Dropdown
      @placement="end"
      @disabled={{this.isDisabled}}
      class="wu-btn-group"
      data-test-wu-split-button
      ...attributes
    >
      <:trigger as |toggle isOpen|>
        <Button
          @variant={{this.variant}}
          @size={{@size}}
          @icon={{@icon}}
          @disabled={{this.isPrimaryDisabled}}
          @onClick={{@onClick}}
          @text={{@label}}
          data-test-wu-split-button-primary
          {{on "keydown" this.keepPrimaryKeys}}
        >
          {{#if (has-block)}}{{yield}}{{else}}{{@label}}{{/if}}
        </Button>
        <button
          type="button"
          class={{this.caretClasses}}
          disabled={{this.isDisabled}}
          aria-label={{this.menuLabel}}
          aria-haspopup="menu"
          aria-expanded={{if isOpen "true" "false"}}
          data-test-wu-split-button-trigger
          {{on "click" toggle}}
        ></button>
      </:trigger>
      <:menu as |close|>
        {{yield close to="menu"}}
      </:menu>
    </Dropdown>
  </template>

  get variant() {
    return this.args.variant ?? 'subtle';
  }

  get caretClasses() {
    const parts = ['wu-btn', 'caret'];
    const variant = VARIANT_CLASSES[this.variant];
    const size = SIZE_MAP[this.args.size];
    if (variant) parts.push(variant);
    if (size) parts.push(size);
    return parts.join(' ');
  }

  get menuLabel() {
    return this.args.menuLabel ?? 'More actions';
  }

  get isDisabled() {
    return Boolean(this.args.disabled);
  }

  // primaryDisabled blocks the primary alone; the caret and its menu stay usable.
  get isPrimaryDisabled() {
    return this.isDisabled || Boolean(this.args.primaryDisabled);
  }

  @action
  keepPrimaryKeys(event) {
    if (MENU_KEYS.includes(event.key)) {
      event.stopPropagation();
    }
  }
}
