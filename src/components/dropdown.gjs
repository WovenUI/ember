import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { isDestroyed, registerDestructor } from '@ember/destroyable';
import { guidFor } from '@ember/object/internals';
import { service } from '@ember/service';
import { cancelTask, runTask } from 'ember-lifeline';
import { resolveStatus } from './-field-status.js';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import willDestroy from '@ember/render-modifiers/modifiers/will-destroy';
import anchor from '../modifiers/anchor.js';
import Input from './input.gjs';

const ALIGNMENTS = ['start', 'center', 'end'];

const CREATE_VALUE = '__wu_dropdown_create__';
const TRIGGER_FOCUSABLE = 'input, button, [tabindex]';

/**
 * @component Woven::Dropdown
 * Picks one value from a list, or opens an action menu from a custom trigger.
 *
 * Three modes. By default a `button.wu-select` trigger opens a listbox; past `@searchThreshold`
 * options a search input appears at the top of it. With `@filterable` the trigger is a combobox
 * `Woven::Input` that filters as you type, and with `@remote` the options come from `@onSearch`.
 * With a `trigger` block the menu is a kit `wu-dropdown` with `role="menu"`, filled from `@options`
 * or from a `menu` block.
 *
 * The root is a `div.wu-dropdown-wrap` (an Ember kit class from `styles/dropdown.scss`). The menu
 * mounts only while open, on the nearest `wu-layer` (inside an open dialog, that dialog's layer),
 * so no ancestor clips it; it is anchored to the root and closes when the root scrolls out of
 * view. Escape closes the menu before a surrounding dialog sees it, and a click outside closes it.
 * Arrow keys move the highlight and skip disabled options; ArrowUp with nothing highlighted lands
 * on the last option. Enter picks, Tab closes. After a pick focus returns to the trigger, or stays
 * on the filter input, where a click opens the menu again. Without `@value` the component keeps the
 * last pick itself.
 *
 * @renders wu-select, wu-dropdown, wu-autocomplete, wu-autocomplete-list, wu-autocomplete-empty
 * @arg options {array} [[]] - Strings, or objects with `value`, `label`, `group`, `icon`, `danger`, `disabled`, `separator`; ignored when `@remote`. Grouped options are kept together; separators show only in a flat, unfiltered list
 * @arg value {any} - Controlled selected value; omit for uncontrolled mode
 * @arg selectedLabel {string} - Label for a value not present in the options (remote picks); with `@searchOnOpen` that pick is pinned on top of the first page
 * @arg placeholder {string} [Select...] - Trigger label while nothing is selected; with `@filterable` the input placeholder, which defaults to `Search...`
 * @arg ariaLabel {string} - `aria-label` of the trigger button or the filter input
 * @arg placement {up | end} - Menu position: below and start-aligned by default, end-aligned with end, above the trigger with up; other values render the default
 * @arg align {start | center | end} - `data-wu-align` on the root for trigger text alignment; any of the three also makes the menu at least as wide as the trigger
 * @arg optionsAlign {start | center | end} - `data-wu-options-align` on the menu: text alignment inside it, independent of the trigger
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg` on the `wu-select` trigger, or forwarded to the filter input; xs renders sm and xl renders lg
 * @arg disabled {boolean} [false] - Disables the trigger or the filter input; the menu does not open
 * @arg status {error | warning | success} - Written on the trigger or the filter input; error sets `aria-invalid`, the only state the kit styles. Wins over `@invalid` and `@valid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`
 * @arg searchable {boolean} [true] - Set false to suppress the in-menu search
 * @arg searchThreshold {number} [8] - Option count above which the in-menu search renders
 * @arg searchPlaceholder {string} [Search...] - Placeholder of the in-menu search
 * @arg filter {function} - `(options, term)` returning the matching options; replaces the built-in label and group match for local options
 * @arg filterable {boolean} [false] - Replaces the trigger button with a combobox input that filters the options; no in-menu search
 * @arg remote {boolean} [false] - Options come from `@onSearch` instead of `@options`; use with `@filterable`
 * @arg minChars {number} [1] - Characters required before a remote search or a create row; the create row always needs a typed term
 * @arg searchDebounce {number} [250] - Milliseconds between the last keystroke and `@onSearch`
 * @arg searchOnOpen {boolean} [false] - With `@remote`: calls `@onSearch` with an empty term when the menu opens, once per instance, so a first page shows before typing
 * @arg allowCreate {boolean} [false] - Offers an `Add` row for a typed term that matches no option label
 * @arg promptText {string} [Type to search] - Empty-menu text before a remote search
 * @arg emptyText {string} [No results found] - Empty-menu text when nothing matches
 * @callback onSelect (value, option) - An option was picked: `option` is the normalized option, its `item` the original entry. After a create, the resolved object
 * @callback onSearch (term) => Promise<array> - Remote search; resolve an array of options. Stale results and rejections are discarded
 * @callback onCreate (term) => Promise<option> - Create row chosen; resolve an object with `value` (or `id`) and `label` to select it, or null to close without selecting
 * @callback onClear () - Filter input cleared, or a remote pick erased by emptying the input
 * @callback onOpen () - The menu opened from the trigger; not called when focus opens a filterable input
 * @block trigger - Custom trigger; yields `(toggle, isOpen)`. Switches the menu to a kit `wu-dropdown` with `role="menu"`
 * @block menu - With a `trigger` block: your own items in place of `@options`; yields `(close)`. Give each item `role="menuitem"` (or `menuitemradio`) and `wu-dropdown-item`; arrows move focus between them and a click on one closes the menu after its own handlers
 * @attribute ...attributes - Lands on the `wu-dropdown-wrap` root
 * @state aria-expanded - On the trigger or the filter input while the menu is open
 * @state aria-invalid - `true` on the trigger button while the status is error
 * @state data-wu-status - The resolved status on the trigger button
 * @state data-placeholder - `true` on `wu-dropdown-value` while nothing is selected
 * @state aria-selected - `true` on the highlighted listbox option
 * @state aria-checked - `true` on the selected listbox option, which also shows `wu-dropdown-check`
 * @state data-wu-menu-block - `true` on the menu while a `menu` block renders it
 * @example hbs
 *   <Woven::Dropdown @options={{this.areaOptions}} @value={{this.area}} @placeholder="Select an area" @onSelect={{this.updateArea}} />
 * @example hbs
 *   <Woven::Dropdown @options={{this.rowActions}} @onSelect={{this.runAction}} @searchable={{false}}>
 *     <:trigger as |toggle isOpen|>
 *       <Woven::Button @icon="dots-three" @shape="square" @onClick={{toggle}} aria-label="Row actions" aria-expanded={{if isOpen "true" "false"}} />
 *     </:trigger>
 *   </Woven::Dropdown>
 * @example hbs
 *   <Woven::Dropdown
 *     @filterable={{true}}
 *     @remote={{true}}
 *     @minChars={{2}}
 *     @value={{this.remoteValue}}
 *     @selectedLabel={{this.remoteLabel}}
 *     @placeholder="Search areas"
 *     @onSearch={{this.searchAreas}}
 *     @onSelect={{this.selectRemote}}
 *     @onClear={{this.clearRemote}}
 *   />
 * @example hbs
 *   <Woven::Dropdown @filterable={{true}} @allowCreate={{true}} @options={{this.types}} @onCreate={{this.createType}} @onSelect={{this.selectType}} />
 * @since 1.0.0
 */
export default class WovenDropdownComponent extends Component {
  <template>
    {{! Block param is `row`/`grp`, never `option` - that would shadow <option>. }}
    <div
      class="wu-dropdown-wrap"
      data-wu-align={{this.align}}
      data-test-wu-dropdown
      {{didInsert this.registerRoot}}
      {{on "keydown" this.handleKeydown}}
      ...attributes
    >
      {{#if (has-block "trigger")}}
        {{yield this.toggle this.isOpen to="trigger"}}
      {{else if @filterable}}
        <Input
          @value={{this.inputValue}}
          @size={{@size}}
          @disabled={{@disabled}}
          @placeholder={{this.filterPlaceholder}}
          @clearable={{true}}
          @onInput={{this.onFilterInput}}
          @onClear={{this.onFilterClear}}
          @status={{this.status}}
          role="combobox"
          aria-label={{@ariaLabel}}
          aria-expanded={{if this.isOpen "true" "false"}}
          aria-controls={{this.listboxId}}
          aria-autocomplete="list"
          aria-activedescendant={{this.activeDescendant}}
          data-test-wu-dropdown-filter
          {{on "focus" this.onFilterFocus}}
          {{on "click" this.onFilterFocus}}
        />
      {{else}}
        {{! With in-menu search the search input is the one combobox; the trigger stays a button. }}
        <button
          type="button"
          role={{unless this.showSearch "combobox"}}
          class={{this.triggerClasses}}
          disabled={{@disabled}}
          aria-haspopup="listbox"
          aria-label={{@ariaLabel}}
          aria-expanded={{if this.isOpen "true" "false"}}
          aria-controls={{unless this.showSearch this.listboxId}}
          aria-activedescendant={{unless this.showSearch this.activeDescendant}}
          aria-invalid={{if (eq this.status "error") "true"}}
          data-wu-status={{this.status}}
          title={{this.triggerTitle}}
          data-test-wu-dropdown-trigger
          {{on "click" this.toggle}}
        >
          <span
            class="wu-dropdown-value"
            data-placeholder={{unless this.selectedLabel "true"}}
            data-test-wu-dropdown-value
          >{{this.triggerLabel}}</span>
        </button>
      {{/if}}

      {{! Hosted on the nearest .wu-layer so no ancestor can clip it; mounted only while open. }}
      {{#if this.isOpen}}
        {{#in-element this.layerElement insertBefore=null}}
          {{#if (has-block "trigger")}}
            <div
              class="wu-dropdown"
              id={{this.menuId}}
              role="menu"
              popover="manual"
              data-wu-options-align={{this.optionsAlign}}
              data-wu-menu-block={{if (has-block "menu") "true"}}
              data-test-wu-dropdown-menu
              {{didInsert this.registerMenu}}
              {{willDestroy this.forgetMenu}}
              {{on "keydown" this.handleKeydown}}
              {{on "click" this.onMenuBlockClick}}
              {{anchor
                this.rootElement
                placement=this.anchorPlacement
                align=this.anchorAlign
                matchWidth=this.matchWidth
                onDismiss=this.close
              }}
            >
              {{#if (has-block "menu")}}
                {{yield this.close to="menu"}}
              {{else if this.hasResults}}
                {{#each this.sections key="@index" as |grp|}}
                  {{#if grp.group}}
                    <div
                      class="wu-dropdown-group"
                      role="presentation"
                    >{{grp.group}}</div>
                  {{/if}}
                  {{#each grp.rows key="@index" as |row|}}
                    {{#if row.separator}}
                      <hr class="wu-dropdown-separator" />
                    {{else}}
                      <button
                        type="button"
                        id={{row.id}}
                        class="wu-dropdown-item {{if row.option.danger 'danger'}}"
                        role="menuitem"
                        tabindex="-1"
                        title={{row.option.label}}
                        disabled={{row.option.disabled}}
                        data-test-wu-dropdown-item
                        {{on "click" (fn this.select row.option)}}
                      >
                        {{#if row.option.icon}}
                          <span
                            class="wu-dropdown-icon"
                            aria-hidden="true"
                          >{{row.option.icon}}</span>
                        {{/if}}
                        <span class="wu-dropdown-label">{{row.option.label}}</span>
                      </button>
                    {{/if}}
                  {{/each}}
                {{/each}}
              {{else}}
                <p class="wu-dropdown-empty" role="status">{{this.emptyText}}</p>
              {{/if}}
            </div>
          {{else}}
            {{! Kit autocomplete motion keys on the list being a child of .wu-autocomplete. }}
            <div class="wu-autocomplete">
              <div
                class={{if
                  this.emptyOnly
                  "wu-autocomplete-empty"
                  "wu-autocomplete-list"
                }}
                role={{if this.emptyOnly "status"}}
                data-wu-options-align={{this.optionsAlign}}
                data-test-wu-dropdown-menu
                {{didInsert this.registerMenu}}
                {{willDestroy this.forgetMenu}}
                {{on "keydown" this.handleKeydown}}
                {{! template-lint-disable no-pointer-down-event-binding }}
                {{on "mousedown" this.keepFocus}}
                {{anchor
                  this.rootElement
                  placement=this.anchorPlacement
                  align=this.anchorAlign
                  matchWidth=this.matchWidth
                  onDismiss=this.close
                }}
              >
                {{#if this.showSearch}}
                  {{! No keydown here: bubbles to the root handler; binding both double-steps the highlight. }}
                  <div class="wu-dropdown-search">
                    <Input
                      @value={{this.searchText}}
                      @size="sm"
                      @placeholder={{if
                        @searchPlaceholder
                        @searchPlaceholder
                        "Search..."
                      }}
                      @onInput={{this.updateSearch}}
                      role="combobox"
                      aria-expanded="true"
                      aria-controls={{this.listboxId}}
                      aria-autocomplete="list"
                      aria-activedescendant={{this.activeDescendant}}
                      data-test-wu-dropdown-search
                    />
                  </div>
                {{/if}}

                {{#if this.hasResults}}
                  <div id={{this.menuId}} role="listbox">
                    {{#each this.sections key="@index" as |grp|}}
                      {{#if grp.group}}
                        <div
                          class="wu-dropdown-group"
                          role="presentation"
                        >{{grp.group}}</div>
                      {{/if}}
                      {{#each grp.rows key="@index" as |row|}}
                        {{#if row.separator}}
                          <hr class="wu-dropdown-separator" />
                        {{else}}
                          <div
                            id={{row.id}}
                            class="wu-autocomplete-option
                              {{if row.option.isCreate 'create'}}"
                            role="option"
                            aria-selected={{if row.highlighted "true" "false"}}
                            aria-checked={{if row.selected "true"}}
                            aria-disabled={{if row.option.disabled "true"}}
                            title={{row.option.label}}
                            data-test-wu-dropdown-item
                            data-test-wu-dropdown-create={{row.option.isCreate}}
                            {{on "click" (fn this.select row.option)}}
                          >
                            {{#if row.option.icon}}
                              <span
                                class="wu-dropdown-icon"
                                aria-hidden="true"
                              >{{row.option.icon}}</span>
                            {{/if}}
                            <span
                              class="wu-dropdown-label"
                            >{{row.option.label}}</span>
                            {{#if row.selected}}
                              <span
                                class="wu-dropdown-check"
                                aria-hidden="true"
                              ></span>
                            {{/if}}
                          </div>
                        {{/if}}
                      {{/each}}
                    {{/each}}
                  </div>
                {{else if this.emptyOnly}}
                  {{this.emptyText}}
                {{else}}
                  <p class="wu-dropdown-empty" role="status">{{this.emptyText}}</p>
                {{/if}}
              </div>
            </div>
          {{/if}}
        {{/in-element}}
      {{/if}}
    </div>
  </template>

  @service layer;

  menuId = `wu-menu-${guidFor(this)}`;

  @tracked isOpen = false;
  @tracked searchText = '';
  @tracked highlightedIndex = -1;
  @tracked internalValue = undefined;
  @tracked remoteOptions = [];
  @tracked isSearching = false;
  @tracked isCreating = false;

  rootElement = null;
  menuElement = null;
  clickOutsideHandler = null;
  escapeHandler = null;
  searchTimer = null;
  searchSeq = 0;
  // The first page from @searchOnOpen is fetched once per instance; typed terms always hit @onSearch.
  browseCache = null;

  // Inside an open dialog the menu must render in that dialog's layer, or it is inert.
  get layerElement() {
    return this.layer.elementFor(this.rootElement);
  }

  // The menu lives on .wu-layer; these map the kit's placement args to the anchor.
  get anchorPlacement() {
    return this.args.placement === 'up' ? 'top' : 'bottom';
  }

  get anchorAlign() {
    return this.args.placement === 'end' ? 'end' : 'start';
  }

  // Select-like dropdowns keep the menu at least as wide as the trigger.
  get matchWidth() {
    return ALIGNMENTS.includes(this.args.align);
  }

  // Controlled when @value is passed; otherwise falls back to internal state after a pick.
  get currentValue() {
    return this.args.value !== undefined ? this.args.value : this.internalValue;
  }

  constructor() {
    super(...arguments);
    this.clickOutsideHandler = (event) => {
      if (
        this.isOpen &&
        this.rootElement &&
        !this.rootElement.contains(event.target) &&
        !this.menuElement?.contains(event.target)
      ) {
        this.close();
      }
    };
    // Escape closes only the menu wherever focus is, before a dialog's cancel can see it.
    this.escapeHandler = (event) => {
      if (this.isOpen && event.key === 'Escape') {
        event.preventDefault();
        event.stopPropagation();
        this.rootElement?.querySelector(TRIGGER_FOCUSABLE)?.focus();
        this.close();
      }
    };
    document.addEventListener('click', this.clickOutsideHandler, true);
    document.addEventListener('keydown', this.escapeHandler, true);
    registerDestructor(this, () => {
      document.removeEventListener('click', this.clickOutsideHandler, true);
      document.removeEventListener('keydown', this.escapeHandler, true);
      this.clickOutsideHandler = null;
      this.escapeHandler = null;
    });
  }

  get align() {
    return ALIGNMENTS.includes(this.args.align) ? this.args.align : null;
  }

  // Independent of the trigger: a menu can center options while a select keeps them at start.
  get optionsAlign() {
    return ALIGNMENTS.includes(this.args.optionsAlign)
      ? this.args.optionsAlign
      : null;
  }

  // `@status` (`error | warning | success`, `@invalid`/`@valid` aliases) lands on
  // the trigger button, or on the filter input when `@filterable`.
  get status() {
    return resolveStatus(this.args);
  }

  get triggerClasses() {
    const size = SIZE_MAP[this.args.size];
    return size ? `wu-select ${size}` : 'wu-select';
  }

  get emptyOnly() {
    return !this.hasResults && !this.showSearch;
  }

  optionId(index) {
    return `${this.menuId}-${index}`;
  }

  // The listbox id while it is rendered, so aria-controls never points at a missing element.
  get listboxId() {
    return this.isOpen && this.hasResults ? this.menuId : null;
  }

  get activeDescendant() {
    if (!this.isOpen || this.highlightedIndex < 0) {
      return null;
    }
    return this.optionId(this.highlightedIndex);
  }

  get optionSource() {
    if (!this.args.remote) {
      return this.args.options || [];
    }
    const pinned = this.pinnedCurrent;
    return pinned ? [pinned, ...this.remoteOptions] : this.remoteOptions;
  }

  // The first page loaded on open may not hold the current pick, so it is listed on top.
  get pinnedCurrent() {
    const value = this.args.value;
    if (
      !this.args.searchOnOpen ||
      this.searchText.trim() ||
      value === null ||
      value === undefined ||
      !this.args.selectedLabel ||
      this.remoteOptions.some((o) => o?.value === value)
    ) {
      return null;
    }
    return { value, label: this.args.selectedLabel, isCurrentPick: true };
  }

  // Accepts {value,label,group,icon,danger,disabled} objects or plain strings.
  @cached
  get normalizedOptions() {
    return this.optionSource.map((entry) => {
      const isObject = entry !== null && typeof entry === 'object';
      const value = isObject ? entry.value : entry;
      return {
        value,
        label: isObject ? (entry.label ?? value) : entry,
        group: isObject ? (entry.group ?? null) : null,
        icon: isObject ? (entry.icon ?? null) : null,
        danger: isObject ? Boolean(entry.danger) : false,
        disabled: isObject ? Boolean(entry.disabled) : false,
        // { separator: true } renders a divider instead of a clickable item.
        separator: isObject ? Boolean(entry.separator) : false,
        item: isObject ? (entry.item ?? entry) : entry,
      };
    });
  }

  // Separators are decoration: they must never be selectable or land under the keyboard cursor.
  @cached
  get matchedOptions() {
    const term = this.searchText.trim().toLowerCase();
    const all = this.normalizedOptions.filter((o) => !o.separator);
    // @filter(options, term) replaces the built-in substring match for local options.
    let matched = all.slice();
    if (term && !this.args.remote) {
      matched = this.args.filter
        ? this.args.filter(all, term)
        : all.filter(
            (o) =>
              String(o.label).toLowerCase().includes(term) ||
              String(o.group ?? '')
                .toLowerCase()
                .includes(term),
          );
    }

    if (!matched.some((o) => o.group)) {
      return matched;
    }

    // Keep same-group entries contiguous so the flat keyboard index matches the visual order.
    const order = [];
    const byGroup = new Map();
    matched.forEach((o) => {
      const key = o.group || '';
      if (!byGroup.has(key)) {
        byGroup.set(key, []);
        order.push(key);
      }
      byGroup.get(key).push(o);
    });
    return order.flatMap((key) => byGroup.get(key));
  }

  get minChars() {
    return this.args.minChars ?? 1;
  }

  get createRow() {
    if (!this.args.allowCreate) {
      return null;
    }
    const term = this.searchText.trim();
    if (!term || term.length < this.minChars || this.isSearching) {
      return null;
    }
    const exists = this.normalizedOptions.some(
      (o) => String(o.label).trim().toLowerCase() === term.toLowerCase(),
    );
    if (exists) {
      return null;
    }
    return {
      value: CREATE_VALUE,
      label: this.isCreating ? 'Creating...' : `Add "${term}"`,
      group: null,
      icon: null,
      danger: false,
      disabled: this.isCreating,
      separator: false,
      isCreate: true,
    };
  }

  @cached
  get filteredOptions() {
    const row = this.createRow;
    return row ? [row, ...this.matchedOptions] : this.matchedOptions;
  }

  row(option, index) {
    return {
      option,
      index,
      id: this.optionId(index),
      selected: option.value === this.currentValue,
      highlighted: index === this.highlightedIndex,
    };
  }

  // Separators only make sense in the unfiltered, ungrouped list order.
  get keepsSeparators() {
    if (this.args.remote || this.args.allowCreate || this.args.filterable) {
      return false;
    }
    return (
      !this.searchText.trim() && !this.normalizedOptions.some((o) => o.group)
    );
  }

  // Flat index is assigned here so keyboard nav and rendering agree.
  @cached
  get sections() {
    if (this.keepsSeparators) {
      let index = -1;
      const rows = this.normalizedOptions.map((option) => {
        if (option.separator) {
          return { separator: true };
        }
        index += 1;
        return this.row(option, index);
      });
      return [{ group: null, rows }];
    }
    const groups = [];
    let current = null;
    this.filteredOptions.forEach((option, index) => {
      const name = option.group || null;
      if (!current || current.group !== name) {
        current = { group: name, rows: [] };
        groups.push(current);
      }
      current.rows.push(this.row(option, index));
    });
    return groups;
  }

  get showSearch() {
    if (this.args.filterable || this.args.searchable === false) {
      return false;
    }
    const threshold = this.args.searchThreshold ?? 8;
    return this.normalizedOptions.length > threshold;
  }

  get hasResults() {
    return this.filteredOptions.length > 0;
  }

  get selectedLabel() {
    const match = this.normalizedOptions.find(
      (o) => o.value === this.currentValue,
    );
    if (match) {
      return match.label;
    }
    return this.args.selectedLabel ?? '';
  }

  // An empty-valued pick is a placeholder-like "All ..." option, so it gets no title.
  get triggerTitle() {
    const value = this.currentValue;
    if (value === '' || value === null || value === undefined) {
      return null;
    }
    return this.selectedLabel || null;
  }

  get triggerLabel() {
    return this.selectedLabel || (this.args.placeholder ?? 'Select...');
  }

  get inputValue() {
    return this.isOpen ? this.searchText : this.selectedLabel;
  }

  // While open the input holds the search, so the current pick shows as the placeholder.
  get filterPlaceholder() {
    if (this.isOpen && this.selectedLabel) {
      return this.selectedLabel;
    }
    return this.args.placeholder ?? 'Search...';
  }

  get emptyText() {
    if (this.isSearching) {
      return 'Searching...';
    }
    if (
      this.args.remote &&
      !this.searchText.trim() &&
      !this.args.searchOnOpen
    ) {
      return this.args.promptText ?? 'Type to search';
    }
    return this.args.emptyText ?? 'No results found';
  }

  @action
  registerRoot(element) {
    this.rootElement = element;
  }

  @action
  registerMenu(element) {
    this.menuElement = element;
    // Shown before the anchor measures it; kit open styles key on :popover-open.
    if (element.hasAttribute('popover')) element.showPopover?.();
  }

  @action
  forgetMenu(element) {
    if (this.menuElement === element) {
      this.menuElement = null;
    }
  }

  // Options are not focusable; a press on one must not move focus off the trigger or search box.
  @action
  keepFocus(event) {
    if (!event.target.closest('input')) {
      event.preventDefault();
    }
  }

  // Focus that was inside the hosted menu goes back to the trigger.
  returnFocus() {
    const active = document.activeElement;
    if (active && this.menuElement?.contains(active)) {
      this.rootElement?.querySelector(TRIGGER_FOCUSABLE)?.focus();
    }
  }

  @action
  toggle() {
    if (this.args.disabled) {
      return;
    }
    if (this.isOpen) {
      this.close();
      return;
    }
    this.isOpen = true;
    this.highlightedIndex = -1;
    this.focusSearch();
    this.loadOnOpen();
    this.args.onOpen?.();
  }

  loadOnOpen() {
    if (this.args.remote && this.args.searchOnOpen) {
      this.runRemoteSearch();
    }
  }

  focusSearch() {
    runTask(
      this,
      () => {
        this.menuElement?.querySelector('.wu-dropdown-search input')?.focus();
      },
      0,
    );
  }

  @action
  close() {
    this.returnFocus();
    this.isOpen = false;
    this.searchText = '';
    this.highlightedIndex = -1;
    if (this.args.remote) {
      this.remoteOptions = [];
      this.searchSeq += 1;
      this.isSearching = false;
    }
  }

  @action
  select(option) {
    if (option.disabled) {
      return;
    }
    if (option.value === CREATE_VALUE) {
      this.runCreate();
      return;
    }
    if (option.item?.isCurrentPick) {
      this.close();
      return;
    }
    this.internalValue = option.value;
    this.args.onSelect?.(option.value, option);
    this.close();
  }

  async runCreate() {
    const term = this.searchText.trim();
    if (!term || this.isCreating) {
      return;
    }
    this.isCreating = true;
    try {
      const created = await this.args.onCreate?.(term);
      if (isDestroyed(this)) {
        return;
      }
      if (!created) {
        this.close();
        return;
      }
      const value = created.value ?? created.id;
      this.browseCache = null;
      this.internalValue = value;
      this.args.onSelect?.(value, created);
      this.close();
    } finally {
      if (!isDestroyed(this)) {
        this.isCreating = false;
      }
    }
  }

  // Woven::Input yields (value, event), not a raw DOM event.
  @action
  updateSearch(value) {
    this.searchText = value ?? '';
    this.highlightedIndex = -1;
    if (this.args.remote) {
      this.scheduleRemoteSearch();
    }
  }

  @action
  onFilterInput(value) {
    if (!this.isOpen) {
      this.isOpen = true;
    }
    if (this.args.selectedLabel && !String(value ?? '').trim()) {
      this.args.onClear?.();
    }
    this.updateSearch(value);
  }

  @action
  onFilterFocus() {
    if (this.args.disabled || this.isOpen) {
      return;
    }
    this.isOpen = true;
    this.loadOnOpen();
  }

  @action
  onFilterClear() {
    this.internalValue = undefined;
    this.args.onClear?.();
    this.updateSearch('');
  }

  scheduleRemoteSearch() {
    if (this.searchTimer) {
      cancelTask(this, this.searchTimer);
    }
    this.searchTimer = runTask(
      this,
      () => this.runRemoteSearch(),
      this.args.searchDebounce ?? 250,
    );
  }

  async runRemoteSearch() {
    const term = this.searchText.trim();
    const seq = ++this.searchSeq;
    const browsing = this.args.searchOnOpen && term === '';
    if (browsing && this.browseCache) {
      this.remoteOptions = this.browseCache;
      this.isSearching = false;
      return;
    }
    if (term.length < this.minChars && !browsing) {
      this.remoteOptions = [];
      this.isSearching = false;
      return;
    }
    this.isSearching = true;
    try {
      const results = await this.args.onSearch?.(term);
      if (isDestroyed(this) || seq !== this.searchSeq) {
        return;
      }
      this.remoteOptions = results ?? [];
      if (browsing) {
        this.browseCache = this.remoteOptions;
      }
    } catch {
      if (!isDestroyed(this) && seq === this.searchSeq) {
        this.remoteOptions = [];
      }
    } finally {
      if (!isDestroyed(this) && seq === this.searchSeq) {
        this.isSearching = false;
      }
    }
  }

  @action
  handleKeydown(event) {
    if (!this.isOpen) {
      if (['ArrowDown', 'ArrowUp', 'Enter'].includes(event.key)) {
        event.preventDefault();
        this.toggle();
      }
      return;
    }

    if (this.menuElement?.hasAttribute('data-wu-menu-block')) {
      this.handleMenuBlockKeydown(event);
      return;
    }

    // A native button also fires click on Enter/Space, which would close then reopen the menu.
    if (['Enter', ' ', 'Spacebar'].includes(event.key)) {
      event.stopPropagation();
    }

    const count = this.filteredOptions.length;

    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault();
        this.moveHighlight(1);
        break;
      case 'ArrowUp':
        event.preventDefault();
        this.moveHighlight(-1);
        break;
      case 'Enter':
        event.preventDefault();
        if (this.highlightedIndex >= 0 && this.highlightedIndex < count) {
          this.select(this.filteredOptions[this.highlightedIndex]);
        }
        break;
      case 'Tab':
        this.close();
        break;
    }
  }

  // Wraps around and skips disabled rows; from no highlight, up lands on the last row.
  moveHighlight(step) {
    const options = this.filteredOptions;
    const count = options.length;
    let index = this.highlightedIndex;
    if (index < 0) {
      index = step > 0 ? -1 : count;
    }
    for (let tries = 0; tries < count; tries += 1) {
      index = (index + step + count) % count;
      if (!options[index].disabled) {
        this.highlightedIndex = index;
        this.scrollToHighlighted();
        return;
      }
    }
  }

  // A pick in a yielded <:menu> closes it on bubbling, after the item's own click handlers have run.
  @action
  onMenuBlockClick(event) {
    if (
      this.menuElement?.hasAttribute('data-wu-menu-block') &&
      event.target.closest('[role^="menuitem"]')
    ) {
      this.close();
    }
  }

  // A yielded <:menu> owns its items: arrows move focus between them, Enter and Space stay native.
  handleMenuBlockKeydown(event) {
    const items = [
      ...this.menuElement.querySelectorAll(
        '[role^="menuitem"]:not([disabled])',
      ),
    ];
    const index = items.indexOf(document.activeElement);
    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault();
        items[(index + 1) % items.length]?.focus();
        break;
      case 'ArrowUp':
        event.preventDefault();
        items[index <= 0 ? items.length - 1 : index - 1]?.focus();
        break;
      case 'Tab':
        this.close();
        break;
    }
  }

  // An action menu moves focus onto the item; a listbox keeps focus and only scrolls.
  scrollToHighlighted() {
    runTask(
      this,
      () => {
        const item = document.getElementById(
          this.optionId(this.highlightedIndex),
        );
        if (!item) {
          return;
        }
        if (this.menuElement?.getAttribute('role') === 'menu') {
          item.focus();
        } else {
          item.scrollIntoView({ block: 'nearest' });
        }
      },
      0,
    );
  }
}
