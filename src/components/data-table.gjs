import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import { cancelTask, runTask } from 'ember-lifeline';
import DataTableOptions from './data-table-options.gjs';
import { on } from '@ember/modifier';
import { fn, hash } from '@ember/helper';
import { and, eq } from 'ember-truth-helpers';
import EmberTable from 'ember-table/components/ember-table/component';
import EmberThResizeHandle from 'ember-table/components/ember-th/resize-handle/component';
import Checkbox from './checkbox.gjs';
import Dropdown from './dropdown.gjs';
import Autocomplete from './autocomplete.gjs';
import Input from './input.gjs';
import StackedLabel from './data-table/stacked-label.gjs';

const SELECT_KEY = '__select__';

const SELECT_COLUMN = {
  name: '',
  valuePath: SELECT_KEY,
  width: 48,
  minWidth: 48,
  isFixed: 'left',
  isResizable: false,
  isSortable: false,
};

const MIRRORED_FIX = { left: 'right', right: 'left' };

const EDITORS = ['text', 'number', 'select', 'search'];
const ROW_CONTROLS =
  'input, button, label, a, select, textarea, .data-table__editor';

/**
 * @component Woven::DataTable
 * Shows rows of records in columns, with optional sorting, selection, pinning, reordering, resizing, tree rows and cell editing.
 *
 * Built on ember-table, which renders the table and its scroller; the component adds the kit
 * classes to them (`wu-table` on the table, `wu-table-scroll` on the scroller). Every row needs a
 * unique `id`: selection, editing and the row test hook match by id, not by identity. Columns are
 * objects with `name`, `valuePath` (dotted paths work), `width`, `minWidth`, `isFixed` (`left` or
 * `right`, only with `@pinColumns`), `isSortable`, `isResizable`, `numeric` (kit `wu-table-num`
 * on header and cells), `editable` (`text`, `number`, `select` or `search`), `options` for a
 * select editor, `onSearch` and `labelKey` for a search editor, `cell` (a component rendered with
 * `@value`, `@row` and `@column` in place of the block) and `stackedLabel` (`false` hides the kit
 * `wu-table-label` that `stacked` rows show).
 *
 * `@showOptions` adds the inner column picker (`data-table-options`, not used on its own): a
 * subtle "Table options" button opening a `Woven::Popover` titled "Columns", with one
 * `Woven::Checkbox` per non-pinned column and a "Reset columns" item when `@tableId` is set.
 * Editing opens on double click; Enter, Tab or blur commit text and number editors, a pick
 * commits select and search editors, Escape cancels, and Tab walks to the next editable cell.
 * Under right to left the column order and pinned sides are mirrored. The wrapper, state and
 * chip classes (`data-table-shell`, `data-table`, `data-table--rtl`, `data-table--tree`,
 * `data-table--row-click`, `data-table--sticky-header`, `data-table--stacked`,
 * `data-table__chips`) come from the package styles, not the kit.
 *
 * @renders wu-table, wu-table-scroll, wu-table-sort, wu-table-num, wu-table-select
 * @arg columns {array} [[]] - Column definitions, shape above; a stable copy is kept per column because ember-table writes widths onto it
 * @arg rows {array} [[]] - Row objects, each with a unique `id`; a `children` array nests rows when `@tree` is set
 * @arg pinColumns {boolean} [false] - Honors `isFixed` on columns; without it every column scrolls
 * @arg reorderable {boolean} [false] - Drag headers to reorder; pinned columns never move
 * @arg sortable {boolean} [false] - Click headers to sort the loaded rows; cycle ascending, descending, cleared
 * @arg showOptions {boolean} [false] - Renders the column picker to hide or show non-pinned columns, and Reset when `@tableId` is set
 * @arg optionsTarget {Element | string} - Element, or id of an element rendered before the table, that hosts the column picker instead of the table toolbar
 * @arg optionsSize {xs | sm | md | lg | xl} [md] - Size of the column picker button
 * @arg tableId {string} - Saves order, hidden columns and widths under `table-{id}` through the `wovenStorage` service; unknown keys are dropped and new columns placed on restore
 * @arg selection {array} [[]] - Selected rows, matched by `id`
 * @arg selectOnRowClick {boolean} [false] - Clicking a row toggles it; only with `@onSelect`, and off while the table is editable
 * @arg tree {boolean} [false] - Rows with a `children` array nest and parents collapse; a row with `isCollapsed: true` starts closed
 * @arg dir {ltr | rtl} - Per table direction override; defaults to the document `dir`
 * @arg hoverable {boolean} [true] - Kit `hover` modifier on the table; pass false to opt out
 * @arg stickyHeader {boolean} [false] - Kit `sticky-header` modifier: the header sticks inside a scroller bounded by `--wu-table--MaxHeight`
 * @arg stacked {boolean} [false] - Kit `stacked` modifier: below the `sm` breakpoint each row is a card, with the first column as its title and each dispatched cell labeled by its column name
 * @arg label {string} - Names the scroll region (`role="region"`, `tabindex="0"`), so keyboard users can focus and scroll a wide table
 * @arg getRowClass {function | string} - Class for each body row: a function is called with the row, a string applies to every row
 * @callback onSelect (rows) - Next selection after a checkbox or row toggle; passing it adds the checkbox column with a tri-state header
 * @callback onRowClick (row, event) - Row clicked outside any control; selection wins when `@selectOnRowClick` is active
 * @callback onSort (sorts) - Sort changed; `sorts` is `[{ valuePath, isAscending }]`, or `[]` when cleared
 * @callback onCellEdit (row, key, value) - A cell commit; passing it enables the editors; an unchanged text or number value is not reported, a select or search pick always is
 * @block default - Cell content for columns without `cell`; yields a hash: `key`, `value`, `row`, `depth`, `hasChildren`, `isCollapsed`
 * @attribute ...attributes - Lands on the `data-table-shell` root
 * @state aria-sort - `ascending` or `descending` on the sorted header cell
 * @state data-wu-child - `true` on nested rows in a tree
 * @state data-wu-editable - `true` on cells whose column has an editor
 * @example hbs
 *   <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} as |cell|>
 *     {{#if (eq cell.key "role")}}
 *       <Woven::Badge @variant="info" @text={{cell.value}} />
 *     {{else}}
 *       {{cell.value}}
 *     {{/if}}
 *   </Woven::DataTable>
 * @example hbs
 *   <Woven::DataTable
 *     @columns={{this.pinnedColumns}}
 *     @rows={{this.rows}}
 *     @pinColumns={{true}}
 *     @sortable={{true}}
 *     @showOptions={{true}}
 *     @tableId="contacts"
 *     as |cell|
 *   >
 *     {{cell.value}}
 *   </Woven::DataTable>
 * @example hbs
 *   <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @selection={{this.selection}} @onSelect={{this.setSelection}} as |cell|>
 *     {{cell.value}}
 *   </Woven::DataTable>
 * @example hbs
 *   <Woven::DataTable @columns={{this.editableColumns}} @rows={{this.rows}} @onCellEdit={{this.saveCell}} as |cell|>
 *     {{cell.value}}
 *   </Woven::DataTable>
 * @since 1.0.0
 */
export default class DataTableComponent extends Component {
  <template>
    {{! Only file that touches ember-table; swap the library here. }}
    <div class="data-table-shell" dir={{if this.isRtl "rtl" "ltr"}} ...attributes>
      {{#if (and @showOptions this.optionColumns.length)}}
        {{#if this.optionsHost}}
          {{#in-element this.optionsHost insertBefore=null}}
            <this.Options
              @columns={{this.optionColumns}}
              @onToggle={{this.toggleColumn}}
              @onReset={{if @tableId this.resetLayout}}
              @size={{@optionsSize}}
            />
          {{/in-element}}
        {{else}}
          <div class="data-table-shell__toolbar">
            <this.Options
              @columns={{this.optionColumns}}
              @onToggle={{this.toggleColumn}}
              @onReset={{if @tableId this.resetLayout}}
              @size={{@optionsSize}}
            />
          </div>
        {{/if}}
      {{/if}}

      <EmberTable
        class="data-table
          {{if this.isRtl 'data-table--rtl'}}
          {{if this.isTree 'data-table--tree'}}
          {{if this.hasRowClick 'data-table--row-click'}}
          {{if @stickyHeader 'data-table--sticky-header'}}
          {{if @stacked 'data-table--stacked'}}"
        {{this.kitTable
          hover=this.isHoverable
          sticky=@stickyHeader
          stacked=@stacked
          label=@label
        }}
        {{this.startAtReadingEdge}}
        as |t|
      >
        <t.head
          @columns={{this.columns}}
          @widthConstraint="gte-container"
          @resizeMode={{if this.isRtl "fluid" "standard"}}
          @sorts={{this.sorts}}
          @onUpdateSorts={{if @sortable this.updateSorts}}
          @enableReorder={{if @reorderable true false}}
          @onReorder={{this.handleReorder}}
          @onResize={{this.handleResize}}
          as |h|
        >
          <h.row as |r|>
            <r.cell
              class={{this.cellClass r.columnValue}}
              aria-sort={{if
                r.columnMeta.isSorted
                (if r.columnMeta.isSortedAsc "ascending" "descending")
              }}
              as |column columnMeta|
            >
              {{#if (eq column.valuePath "__select__")}}
                <div class="data-table__select">
                  <Checkbox
                    @checked={{this.allSelected}}
                    @indeterminate={{this.someSelected}}
                    @onChange={{this.toggleAll}}
                    aria-label="Select all rows"
                    data-test-data-table-select-all
                  />
                </div>
              {{else}}
                {{#if columnMeta.isSortable}}
                  {{! et-sort-toggle lets the click reach ember-table's header sort handler. }}
                  <button
                    type="button"
                    class="wu-table-sort et-sort-toggle"
                    data-test-data-table-sort={{column.valuePath}}
                    {{on "keyup" this.stopEnterKeyup}}
                    {{this.restoreSortFocus column.valuePath}}
                  ><span>{{column.name}}</span></button>
                {{else}}
                  {{column.name}}
                {{/if}}
                <EmberThResizeHandle @columnMeta={{columnMeta}} />
              {{/if}}
            </r.cell>
          </h.row>
        </t.head>
        <t.body
          @rows={{@rows}}
          @renderAll={{true}}
          @enableTree={{this.isTree}}
          @enableCollapse={{this.isTree}}
          @checkboxSelectionMode="none"
          @rowSelectionMode="none"
          as |b|
        >
          <b.row
            class={{this.rowClassFor b.rowValue}}
            data-wu-child={{if b.rowMeta.depth "true"}}
            @onClick={{this.handleRowClick}}
            data-test-data-table-row={{b.rowValue.id}}
            as |r|
          >
            <r.cell
              class={{this.cellClass r.columnValue}}
              as |value column row cellMeta columnMeta rowMeta|
            >
              {{#if (eq column.valuePath "__select__")}}
                <div class="data-table__select">
                  <Checkbox
                    @checked={{this.isRowSelected row}}
                    @onChange={{fn this.toggleRow row}}
                    aria-label="Select row"
                    data-test-data-table-select-row
                  />
                </div>
              {{else if (this.isEditing row column)}}
                <div
                  class="data-table__editor"
                  data-key={{column.valuePath}}
                  data-test-data-table-editor={{column.valuePath}}
                  {{this.focusEditor}}
                  {{on "keydown" this.handleEditorKeydown}}
                  {{on "focusout" this.handleEditorFocusOut}}
                >
                  {{#if (eq column.editable "select")}}
                    <Dropdown
                      @filterable={{true}}
                      @options={{column.options}}
                      @value={{value}}
                      @size="sm"
                      @align="start"
                      @onSelect={{this.commitPick}}
                    />
                  {{else if (eq column.editable "search")}}
                    <Autocomplete
                      @onSearch={{column.onSearch}}
                      @labelKey={{column.labelKey}}
                      @selectedName={{this.searchLabel}}
                      @size="sm"
                      @onSelect={{this.commitSearchPick}}
                    />
                  {{else}}
                    <Input
                      @type={{if (eq column.editable "number") "number" "text"}}
                      @size="sm"
                      @value={{this.draft}}
                      @onInput={{this.setDraft}}
                    />
                  {{/if}}
                </div>
              {{else}}
                <div
                  class="data-table__cell"
                  data-wu-editable={{if (this.editorFor column) "true"}}
                  {{on "dblclick" (fn this.startEdit row column)}}
                >
                  {{~#if column.cell}}
                    <StackedLabel @column={{column}} />
                    <column.cell @value={{value}} @row={{row}} @column={{column}} />
                  {{else~}}
                    {{yield
                      (hash
                        key=column.valuePath
                        value=value
                        row=row
                        depth=rowMeta.depth
                        hasChildren=rowMeta.canCollapse
                        isCollapsed=rowMeta.isCollapsed
                      )
                    }}
                  {{~/if~}}
                </div>
              {{/if}}
            </r.cell>
          </b.row>
        </t.body>
      </EmberTable>
    </div>
  </template>

  @service wovenStorage;
  @service layer;

  Options = DataTableOptions;

  // ember-table math is LTR only; RTL mirrors columns instead. A getter, not a
  // field: as a field it froze at construction and stayed stale when the
  // direction changed after mount.
  get isRtl() {
    return (this.args.dir ?? document.documentElement.dir) === 'rtl';
  }

  // Resolves @getRowClass for one row: a function is called per row, a string
  // applies to every row, anything else is ignored rather than breaking render.
  rowClassFor = (row) => {
    const arg = this.args.getRowClass;
    if (typeof arg === 'function') return arg(row) ?? '';
    return typeof arg === 'string' ? arg : '';
  };

  // One stable copy per column: ember-table writes widths onto it.
  copies = new Map();

  @tracked order = [];
  @tracked hidden = [];
  @tracked layoutVersion = 0;
  @tracked sorts = [];

  constructor() {
    super(...arguments);
    this.buildColumns();
    this.restoreLayout();
  }

  get isSelectable() {
    return Boolean(this.args.onSelect);
  }

  get defs() {
    return this.isSelectable
      ? [SELECT_COLUMN, ...(this.args.columns ?? [])]
      : [...(this.args.columns ?? [])];
  }

  buildColumns() {
    this.copies = new Map();
    for (const def of this.defs) {
      const copy = { ...def };
      if (!this.args.pinColumns) delete copy.isFixed;
      if (copy.isFixed) {
        copy.isReorderable = false;
        if (this.isRtl) copy.isFixed = MIRRORED_FIX[copy.isFixed];
      }
      this.copies.set(copy.valuePath, copy);
    }
    this.order = this.defs.map((def) => def.valuePath);
    this.hidden = [];
  }

  // Cached: reorder mutates this array in place.
  @cached
  get columns() {
    this.layoutVersion;
    const visible = this.order
      .filter((key) => !this.hidden.includes(key))
      .map((key) => this.copies.get(key));
    return this.isRtl ? visible.reverse() : visible;
  }

  // Pinned columns always stay visible.
  @cached
  get optionColumns() {
    return this.order
      .map((key) => this.copies.get(key))
      .filter((column) => !column.isFixed)
      .map((column) => ({
        key: column.valuePath,
        name: column.name,
        visible: !this.hidden.includes(column.valuePath),
      }));
  }

  // `@optionsTarget`: an element (tracked by the page, so a late host works) or the id of one rendered before the table.
  get optionsHost() {
    const target = this.args.optionsTarget;
    if (target instanceof Element) return target;
    return typeof target === 'string' ? document.getElementById(target) : null;
  }

  @action toggleColumn(key) {
    this.hidden = this.hidden.includes(key)
      ? this.hidden.filter((item) => item !== key)
      : [...this.hidden, key];
    this.saveLayout();
  }

  // Read the in-place reorder back, keeping hidden columns in their slots.
  @action handleReorder() {
    const shown = this.columns.map((column) => column.valuePath);
    const logical = this.isRtl ? [...shown].reverse() : shown;
    let next = 0;
    this.order = this.order.map((key) =>
      this.hidden.includes(key) ? key : logical[next++],
    );
    this.saveLayout();
  }

  // ember-table cycles none, desc, asc; convention is none, asc, desc.
  // Client-side sort by default; `@onSort` lets a page sort on the server.
  @action updateSorts(incoming) {
    const previous = this.sorts;
    const changed = (sort) =>
      !previous.some(
        (p) =>
          p.valuePath === sort.valuePath && p.isAscending === sort.isAscending,
      );
    const dropped = (sort) =>
      !incoming.some((s) => s.valuePath === sort.valuePath);
    const clicked = incoming.find(changed) ?? previous.find(dropped);
    if (!clicked) return;

    const was = previous.find((p) => p.valuePath === clicked.valuePath);
    const others = incoming.filter((s) => s.valuePath !== clicked.valuePath);
    const next = !was
      ? { valuePath: clicked.valuePath, isAscending: true }
      : was.isAscending
        ? { valuePath: clicked.valuePath, isAscending: false }
        : null;

    if (document.activeElement?.classList.contains('wu-table-sort')) {
      this.pendingSortFocus = clicked.valuePath;
    }
    this.sorts = next ? [...others, next] : others;
    this.args.onSort?.(this.sorts);
  }

  // ember-table rebuilds the header on every sort; focus returns to the new sort button.
  pendingSortFocus = null;

  restoreSortFocus = modifier((element, [key]) => {
    if (this.pendingSortFocus !== key) return;
    this.pendingSortFocus = null;
    element.focus();
  });

  @action handleResize() {
    this.saveLayout();
  }

  @action resetLayout() {
    if (this.args.tableId) this.wovenStorage.remove(this.layoutKey);
    this.buildColumns();
    // New copies; force the cached columns to rebuild.
    this.layoutVersion++;
  }

  // Pinned columns hold their edge whatever a saved layout says.
  pinToEdges(order) {
    const edge = (key) =>
      this.args.pinColumns
        ? this.defs.find((def) => def.valuePath === key)?.isFixed
        : undefined;
    return [
      ...order.filter((key) => edge(key) === 'left'),
      ...order.filter((key) => edge(key) !== 'left' && edge(key) !== 'right'),
      ...order.filter((key) => edge(key) === 'right'),
    ];
  }

  // Per user: the host scopes wovenStorage keys by user id.
  get layoutKey() {
    return `table-${this.args.tableId}`;
  }

  saveLayout() {
    if (!this.args.tableId) return;
    const widths = {};
    for (const [key, column] of this.copies) {
      if (key !== SELECT_KEY && typeof column.width === 'number') {
        widths[key] = column.width;
      }
    }
    this.wovenStorage.set(this.layoutKey, {
      order: this.order,
      hidden: this.hidden,
      widths,
    });
  }

  // Drop unknown keys, append new columns.
  restoreLayout() {
    if (!this.args.tableId) return;
    const saved = this.wovenStorage.get(this.layoutKey);
    if (!saved) return;

    const known = new Set(this.copies.keys());
    const defaults = this.defs.map((def) => def.valuePath);
    const order = (saved.order ?? []).filter((key) => known.has(key));
    // A column added since the layout was saved goes after its nearest earlier neighbor.
    defaults.forEach((key, index) => {
      if (order.includes(key)) return;
      const before = defaults
        .slice(0, index)
        .reverse()
        .find((other) => order.includes(other));
      order.splice(before ? order.indexOf(before) + 1 : 0, 0, key);
    });
    this.order = this.pinToEdges(order);

    this.hidden = (saved.hidden ?? []).filter(
      (key) => known.has(key) && !this.copies.get(key).isFixed,
    );

    for (const [key, width] of Object.entries(saved.widths ?? {})) {
      const column = this.copies.get(key);
      if (column && typeof width === 'number') column.width = width;
    }
  }

  get selection() {
    return this.args.selection ?? [];
  }

  get rows() {
    return this.args.rows ?? [];
  }

  get selectedOnPage() {
    return this.rows.filter((row) => this.isRowSelected(row)).length;
  }

  get allSelected() {
    return this.rows.length > 0 && this.selectedOnPage === this.rows.length;
  }

  get someSelected() {
    return this.selectedOnPage > 0 && !this.allSelected;
  }

  // Match by id; reloads create new objects.
  isRowSelected = (row) => this.selection.some((item) => item?.id === row?.id);

  @action toggleRow(row) {
    const next = this.isRowSelected(row)
      ? this.selection.filter((item) => item?.id !== row?.id)
      : [...this.selection, row];
    this.args.onSelect(next);
  }

  @action toggleAll() {
    const pageIds = new Set(this.rows.map((row) => row.id));
    const others = this.selection.filter((item) => !pageIds.has(item?.id));
    this.args.onSelect(this.allSelected ? others : [...others, ...this.rows]);
  }

  // Row click selection is off on editable tables: single and double click must not compete.
  get rowClickSelects() {
    return Boolean(
      this.args.selectOnRowClick && this.isSelectable && !this.isEditable,
    );
  }

  // `@onRowClick(row, event)` opens or navigates; selection wins when both are set.
  get hasRowClick() {
    return this.rowClickSelects || Boolean(this.args.onRowClick);
  }

  // Rows with a `children` array nest (ember-table tree); parents collapse.
  get isTree() {
    return Boolean(this.args.tree);
  }

  // Controls inside a row never toggle it.
  @action handleRowClick({ event, rowValue }) {
    if (!this.hasRowClick) return;
    if (event.target.closest(ROW_CONTROLS)) {
      return;
    }
    if (this.rowClickSelects) {
      this.toggleRow(rowValue);
      return;
    }
    this.args.onRowClick(rowValue, event);
  }

  // ---- cell editing: double-click opens, Enter/Tab/blur commit, Escape cancels ----

  @tracked editing = null;
  @tracked draft = '';

  get isEditable() {
    return Boolean(this.args.onCellEdit);
  }

  editorFor = (column) =>
    this.isEditable && EDITORS.includes(column?.editable)
      ? column.editable
      : null;

  isEditing = (row, column) =>
    Boolean(this.editing) &&
    this.editing.row?.id === row?.id &&
    this.editing.key === column?.valuePath;

  // Current display name for a search editor, whether the cell holds an object or a string.
  get searchLabel() {
    if (!this.editing) return '';
    const { row, key, column } = this.editing;
    const value = row?.[key];
    if (value && typeof value === 'object') {
      return String(value[column.labelKey ?? 'name'] ?? '');
    }
    return value == null ? '' : String(value);
  }

  @action startEdit(row, column) {
    if (!this.editorFor(column)) return;
    const value = row?.[column.valuePath];
    this.draft = value == null ? '' : String(value);
    this.editing = { row, key: column.valuePath, column };
  }

  @action setDraft(value) {
    this.draft = value ?? '';
  }

  @action cancelEdit() {
    this.editing = null;
  }

  // Text and number editors commit their draft; unchanged values are not reported.
  @action commitEdit() {
    const current = this.editing;
    if (!current) return;
    const { row, key, column } = current;
    const before = row?.[key];
    let value = this.draft;
    if (column.editable === 'number') {
      value = value === '' ? null : Number(value);
      // Defensive only: a number input coerces bad entries to '', never NaN, so this
      // path is unreachable through the UI. Kept to stay in the editor rather than
      // discard the value silently if that ever changes.
      if (Number.isNaN(value)) return;
    }
    this.editing = null;
    const same =
      (before == null ? '' : String(before)) ===
      (value == null ? '' : String(value));
    if (same) return;
    this.args.onCellEdit(row, key, value);
  }

  // Select and search editors commit on pick.
  @action commitPick(value) {
    const current = this.editing;
    if (!current) return;
    this.editing = null;
    this.args.onCellEdit(current.row, current.key, value);
  }

  @action commitSearchPick(item) {
    this.commitPick(item);
  }

  @action handleEditorKeydown(event) {
    if (!this.editing) return;
    const kind = this.editing.column.editable;
    const textLike = kind === 'text' || kind === 'number';
    if (event.key === 'Escape') {
      event.preventDefault();
      this.cancelEdit();
    } else if (event.key === 'Enter' && textLike) {
      event.preventDefault();
      this.commitEdit();
    } else if (event.key === 'Tab') {
      // The browser must not move focus itself; the next editor takes it.
      event.preventDefault();
      const next = this.adjacentEditable(event.shiftKey ? -1 : 1);
      if (textLike) this.commitEdit();
      else this.cancelEdit();
      if (next) this.startEdit(next.row, next.column);
    }
  }

  // Focus leaving the editor and its hosted menu ends the edit.
  @action handleEditorFocusOut(event) {
    const wrapper = event.currentTarget;
    const to = event.relatedTarget;
    if (
      to &&
      (wrapper.contains(to) || this.layer.elementFor(wrapper).contains(to))
    ) {
      return;
    }
    if (!this.editing || wrapper.dataset.key !== this.editing.key) return;
    const kind = this.editing.column.editable;
    if (kind === 'text' || kind === 'number') this.commitEdit();
    else this.cancelEdit();
  }

  // Next (or previous) editable cell in reading order, continuing on the next row.
  adjacentEditable(step) {
    const current = this.editing;
    if (!current) return null;
    const editableColumns = this.order
      .filter((key) => !this.hidden.includes(key))
      .map((key) => this.copies.get(key))
      .filter((column) => this.editorFor(column));
    const rows = this.rows;
    const rowIndex = rows.findIndex((row) => row?.id === current.row?.id);
    let columnIndex = editableColumns.findIndex(
      (column) => column.valuePath === current.key,
    );
    let nextRow = rowIndex;
    columnIndex += step;
    if (columnIndex >= editableColumns.length) {
      columnIndex = 0;
      nextRow += 1;
    } else if (columnIndex < 0) {
      columnIndex = editableColumns.length - 1;
      nextRow -= 1;
    }
    if (nextRow < 0 || nextRow >= rows.length) return null;
    return { row: rows[nextRow], column: editableColumns[columnIndex] };
  }

  // The editor takes focus once its own listeners are attached (a filter input
  // opens its menu on focus), so the focus is deferred by one task.
  focusEditor = modifier((element) => {
    const task = runTask(
      this,
      () => {
        const input = element.querySelector('input');
        input?.focus();
        input?.select?.();
      },
      0,
    );
    return () => cancelTask(this, task);
  });

  get isHoverable() {
    return this.args.hoverable !== false;
  }

  cellClass = (column) =>
    [
      column?.numeric ? 'wu-table-num' : '',
      column?.valuePath === SELECT_KEY ? 'wu-table-select' : '',
    ]
      .filter(Boolean)
      .join(' ');

  // Enter on the sort button already clicks it; its keyup must not sort a second time.
  @action stopEnterKeyup(event) {
    if (event.key === 'Enter') event.stopPropagation();
  }

  // ember-table renders the table and its scroller itself, so the kit classes are set here.
  kitTable = modifier((element, positional, { hover, sticky, stacked, label }) => {
    const table = element.querySelector('table');
    if (table) {
      table.classList.add('wu-table');
      table.classList.toggle('hover', Boolean(hover));
      table.classList.toggle('sticky-header', Boolean(sticky));
      table.classList.toggle('stacked', Boolean(stacked));
    }
    const scroll = element.querySelector('.ember-table-overflow');
    if (!scroll) return;
    scroll.classList.add('wu-table-scroll');
    // A labeled region can take keyboard focus, so a wide table scrolls without a mouse.
    if (label) {
      scroll.setAttribute('role', 'region');
      scroll.setAttribute('aria-label', label);
      scroll.setAttribute('tabindex', '0');
    } else {
      scroll.removeAttribute('role');
      scroll.removeAttribute('aria-label');
      scroll.removeAttribute('tabindex');
    }
  });

  // RTL starts scrolled to the reading edge.
  startAtReadingEdge = modifier((element) => {
    if (!this.isRtl) return;
    const overflow = element.querySelector('.ember-table-overflow');
    if (overflow) overflow.scrollLeft = overflow.scrollWidth;
  });
}
