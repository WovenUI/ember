import Component from '@glimmer/component';
import { action } from '@ember/object';
import { not } from 'ember-truth-helpers';
import Dropdown from './dropdown.gjs';

// @onSearch(term) and @onCreate(term) return domain objects; the host owns transport.
// Passing @options (domain objects) switches to a preloaded list filtered locally by @filter.
/**
 * @component Woven::Autocomplete
 * Picks one record from a list filtered as the user types, local or searched remotely, with an optional create row.
 *
 * A thin wrapper over `Woven::Dropdown` in filterable mode: the input is a combobox and the list
 * renders in the kit autocomplete markup. Passing `@options` keeps the records in memory and
 * filters them locally; omitting it switches to remote mode, where `@onSearch` supplies them.
 * Records map to options by `id` for the value and `@labelKey` for the label, and the callbacks
 * receive the record, not the option. Passing `@onCreate` enables the create row.
 *
 * @renders wu-autocomplete, wu-autocomplete-option, wu-input
 * @arg options {array} - Preloaded records, filtered locally; omit for remote mode
 * @arg labelKey {string} [name] - Record property used as the label; `id` is the value
 * @arg filter {(options, term) => array} - Custom local match, forwarded to `Woven::Dropdown`
 * @arg value {any} - Selected record id
 * @arg selectedName {string} - Label of the selected record, shown in the input; forwarded as `@selectedLabel`
 * @arg placeholder {string} - Input placeholder
 * @arg minChars {number} [2] - Characters required before a remote search or a create row; 0 also renders 2
 * @arg searchDebounce {number} [250] - Milliseconds between the last keystroke and `@onSearch`
 * @arg searchOnOpen {boolean} [false] - Remote mode: searches with an empty term when the list opens
 * @arg promptText {string} [Type to search] - Empty list text before a remote search
 * @arg emptyText {string} [No results found] - Empty list text after a search
 * @arg size {xs | sm | md | lg | xl} [md] - Forwarded to the input: kit `sm` or `lg`; xs renders `sm`, xl renders `lg`
 * @arg disabled {boolean} [false] - Disables the input
 * @arg status {error | warning | success} - Validation status on the input; error sets `aria-invalid`
 * @arg invalid {boolean} [false] - Alias for `@status="error"`
 * @arg valid {boolean} [false] - Alias for `@status="success"`
 * @callback onSearch (term) => Promise<array> - Remote mode: resolve the matching records; the host owns transport
 * @callback onCreate (term) => Promise<record> - Enables the create row; resolve the new record to select it, or null to close without selecting
 * @callback onSelect (record) - The chosen or created record
 * @callback onClear () - Selection erased by the clear button or by emptying the input
 * @attribute ...attributes - Lands on the dropdown wrapper around the input
 * @state aria-expanded - On the combobox input, `true` while the list is open
 * @example hbs
 *   <Woven::Autocomplete
 *     @options={{this.buildings}}
 *     @value={{this.buildingId}}
 *     @selectedName={{this.buildingName}}
 *     @placeholder="Search buildings"
 *     @onSelect={{this.pickBuilding}}
 *     @onClear={{this.clearBuilding}}
 *   />
 * @example hbs
 *   <Woven::Autocomplete
 *     @value={{this.tenantId}}
 *     @selectedName={{this.tenantName}}
 *     @placeholder="Search tenants"
 *     @onSearch={{this.searchTenants}}
 *     @onCreate={{this.createTenant}}
 *     @onSelect={{this.pickTenant}}
 *     @onClear={{this.clearTenant}}
 *   />
 * @since 1.0.0
 */
export default class WovenAutocompleteComponent extends Component {
  <template>
    <Dropdown
      @filterable={{true}}
      @remote={{not this.isLocal}}
      @options={{this.options}}
      @filter={{@filter}}
      @align="start"
      @size={{@size}}
      @disabled={{@disabled}}
      @placeholder={{@placeholder}}
      @promptText={{@promptText}}
      @emptyText={{@emptyText}}
      @searchDebounce={{@searchDebounce}}
      @minChars={{if @minChars @minChars 2}}
      @searchOnOpen={{@searchOnOpen}}
      @allowCreate={{this.allowCreate}}
      @selectedLabel={{@selectedName}}
      @value={{@value}}
      @onSearch={{this.search}}
      @onCreate={{this.create}}
      @onSelect={{this.onSelect}}
      @onClear={{@onClear}}
      @status={{@status}}
      @invalid={{@invalid}}
      @valid={{@valid}}
      data-test-wu-autocomplete
      ...attributes
    />
  </template>

  get isLocal() {
    return Array.isArray(this.args.options);
  }

  get options() {
    return this.isLocal
      ? this.args.options.map((item) => this.toOption(item))
      : undefined;
  }

  get allowCreate() {
    return Boolean(this.args.onCreate);
  }

  get labelKey() {
    return this.args.labelKey ?? 'name';
  }

  toOption(item) {
    return { value: item.id, label: item[this.labelKey], item };
  }

  @action
  async search(term) {
    const items = (await this.args.onSearch?.(term)) ?? [];
    return items.map((item) => this.toOption(item));
  }

  @action
  async create(term) {
    const item = await this.args.onCreate?.(term);
    return item ? this.toOption(item) : null;
  }

  @action
  onSelect(value, option) {
    this.args.onSelect?.(option.item ?? option);
  }
}
