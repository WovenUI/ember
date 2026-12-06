import { pageTitle } from 'ember-page-title';
import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';

const COLUMN_SHAPE = [
  { name: 'name', type: 'string', default: '', description: 'Header text and the label in the Columns menu.' },
  { name: 'valuePath', type: 'string', default: '', description: 'Property read from the row; dotted paths such as company.name work. Also the cell.key in the block and the key in the layout store.' },
  { name: 'width', type: 'number', default: '', description: 'Initial width in px. User resizes are saved under @tableId.' },
  { name: 'minWidth', type: 'number', default: '', description: 'Lower bound for resizing.' },
  { name: 'isFixed', type: '"left" | "right"', default: '', description: 'Pins the column, only when @pinColumns is set. Pinned columns cannot be reordered or hidden; the sides swap under RTL.' },
  { name: 'isSortable', type: 'boolean', default: 'true', description: 'Set false to keep a column out of sorting (actions columns).' },
  { name: 'isResizable', type: 'boolean', default: 'true', description: 'Set false to lock the width.' },
  { name: 'numeric', type: 'boolean', default: 'false', description: 'Money, counts and percentages; dates stay start-aligned. Header, cells and the number editor align to the logical end with tabular figures (kit wu-table-num on th and td).' },
  { name: 'editable', type: '"text" | "number" | "select" | "search"', default: '', description: 'Editor opened by double-click when @onCellEdit is set.' },
  { name: 'options', type: 'array', default: '', description: 'Choices for a select editor; strings or value/label objects.' },
  { name: 'onSearch', type: 'function', default: '', description: 'async (term) => items, for a search editor (Woven::Autocomplete). The host owns transport.' },
  { name: 'labelKey', type: 'string', default: '"name"', description: 'Property of a search result, and of an object cell value, shown as the label.' },
];

const CELL_BLOCK = [
  { name: 'cell.key', description: 'The column valuePath.' },
  { name: 'cell.value', description: 'The value read at valuePath.' },
  { name: 'cell.row', description: 'The whole row object.' },
  { name: 'cell.depth', description: 'Nesting depth in a tree table; 0 at the top level.' },
  { name: 'cell.hasChildren', description: 'True on a parent row that can collapse.' },
  { name: 'cell.isCollapsed', description: 'True while a parent row is collapsed.' },
];

const EDITING = [
  { name: 'Open', description: 'Double-click a cell whose column declares editable. The editor takes focus after one task so a filter input can open its menu on focus.' },
  { name: 'Commit', description: 'Text and number: Enter, Tab or blur. Select and search: picking an option commits at once.' },
  { name: 'Cancel', description: 'Escape. Blur also cancels a select or search editor that had no pick.' },
  { name: 'Tab', description: 'Walks to the next editable cell in reading order and continues on the next row; Shift+Tab walks back.' },
  { name: 'Numbers', description: 'An empty number commits null; a non-numeric draft is ignored.' },
  { name: 'Row click', description: 'Row-click selection is switched off while the table is editable.' },
];

const CLASSES = [
  { name: 'data-table__chips', description: 'Flex row with a small gap for tag or badge cells; children never shrink.' },
  { name: 'data-table-shell', description: 'Root wrapper carrying the resolved dir; the Options toolbar sits inside it.' },
  { name: 'data-table', description: 'The ember-table element: outer outline without column lines. Its scroller gets wu-table-scroll and its table wu-table.' },
  { name: 'data-table--rtl / --tree / --row-click / --sticky-header / --stacked', description: 'State classes for the mirrored layout, tree indent, pointer cursor, the bounded scroller height and the frameless card rows.' },
  { name: 'wu-table.hover / sticky-header / stacked', description: 'Kit modifiers set from @hoverable, @stickyHeader and @stacked.' },
  { name: 'wu-table-label / wu-table-actions', description: 'Column name before a dispatched cell value, shown only in stacked rows; wrapper for row action buttons, moved to the card first line.' },
  { name: 'th.wu-table-num / td.wu-table-num', description: 'Set from the numeric column option: end alignment and tabular figures.' },
  { name: 'wu-table-select', description: 'The checkbox column; a checked box tints its row with the kit selected look.' },
  { name: 'wu-table-sort / aria-sort', description: 'Sort button in a sortable header; the sorted header carries aria-sort.' },
  { name: 'tr[data-wu-child]', description: 'Nested row background in a tree.' },
];

const TEST_HOOKS = [
  { name: 'data-test-data-table-row={id}', description: 'Every body row, keyed by the row id.' },
  { name: 'data-test-data-table-options', description: 'The Options button; data-test-data-table-columns wraps the toggles and data-test-data-table-column-toggle={key} marks each.' },
  { name: 'data-test-data-table-reset', description: 'Reset columns button.' },
  { name: 'data-test-data-table-select-all / -select-row', description: 'Header and row checkboxes.' },
  { name: 'data-test-data-table-editor={key}', description: 'The open cell editor wrapper.' },
  { name: 'data-test-data-table-sort={valuePath}', description: 'Sort button in a sortable header.' },
];

const RAW_CLASSES = [
  { name: 'wu-table-scroll', description: 'Scroll region for a wide table with scroll shadows; give it tabindex="0", role="region" and an aria-label.' },
  { name: 'wu-table', description: 'Full-width table; header, row lines and a summary row from tfoot.' },
  { name: 'wu-table.sm / striped / hover / bordered / sticky-header / stacked', description: 'Tighter cells, row stripes, row hover, cell borders, a sticky header and card rows below sm.' },
  { name: 'wu-table-num', description: 'End alignment plus tabular figures for money, counts and percentages. Date columns stay start-aligned.' },
  { name: 'wu-table-sort with aria-sort on the th', description: 'Sort button with arrows; one arrow shows the sorted direction.' },
  { name: 'wu-table-select / wu-table-truncate', description: 'Checkbox column; one-line cell with an ellipsis.' },
];

<template>
  {{pageTitle "Ember table"}}
  <Page
    @id="table"
    @title="Table"
    @subtitle="DataTable, the ember-table wrapper with the kit's table look: pinning, reorder, sort, column options, selection, trees and inline editing."
    @components="Woven::DataTable, wu-table"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::DataTable</code> is the Ember component
        of the WovenUI Ember kit for data tables, built on the ember-table
        library. It is the only file that touches ember-table. It renders the
        kit's
        <code class="wu-code">wu-table</code>
        look, keeps one stable copy per column so widths survive re-renders,
        persists layout per user, and yields one block per cell so pages
        decide how each value renders. Every option below is switched on by
        an argument; a table with only columns and rows is a plain list.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Pinned first and last columns, drag reorder, resize, and a Columns menu with per-user persistence.</span></li>
        <li><span>Client-side sort on the loaded rows with a server hook.</span></li>
        <li><span>Checkbox selection with a tri-state header, optional row-click selection, and a row click callback.</span></li>
        <li><span>Tree rows with collapse carets and depth in the yield.</span></li>
        <li><span>Double-click cell editing with text, number, select and search editors.</span></li>
        <li><span>Card rows on phones, opt-in with @stacked.</span></li>
        <li><span>RTL by mirroring columns, per table or from the page direction.</span></li>
      </ul>
    </Section>

    <Section @title="Setup for list pages" @id="rules">
      <p class="woven-note">A recommended setup for the record lists of an app.</p>
      <ul>
        <li><span>Pass pinColumns, reorderable, sortable, showOptions and a tableId, so every list offers the same Options menu and remembers its layout.</span></li>
        <li><span>Pin the first column and the Actions column, and set isSortable to false on Actions.</span></li>
        <li><span>Add checkbox selection and inline editing only to the lists that need them.</span></li>
        <li><span>Page long lists on the server and put Woven::Pagination under the table.</span></li>
      </ul>
    </Section>

    <Section @title="Columns and rows" @id="columns">
      <Example
        @title="Plain table"
        @note="Columns name the header and the value path; rows carry a unique id. Dotted paths such as company.name read nested values. Choose this when a page only lists records."
        @layout="block"
        @example="table/basic"
      />

      <Example
        @title="The cell block"
        @note="Branch on cell.key to render links, chips or buttons; cell.row gives the whole record. The data-table__chips class keeps tag cells on one line."
        @layout="block"
        @example="table/cell-block"
      />

      <h3 class="woven-subtitle">Column shape</h3>
      <Table @kind="args" @rows={{COLUMN_SHAPE}} />
      <h3 class="woven-subtitle">Cell block</h3>
      <Table @kind="classes" @rows={{CELL_BLOCK}} />
    </Section>

    <Section @title="Layout options" @id="layout">
      <Example
        @title="Pinned columns"
        @note="pinColumns honors isFixed on the column: left keeps the identity column in view while the rest scroll, right keeps actions reachable. Pinned columns cannot be hidden or moved. Scroll the table sideways to see it."
        @layout="block"
        @example="table/pinned"
      />

      <Example
        @title="Reorderable"
        @note="Drag a header to move the column; pinned columns stay put. Use it on wide lists where users compare different fields."
        @layout="block"
        @example="table/reorderable"
      />

      <Example
        @title="Column options"
        @note="showOptions adds the Options button with a Columns menu of the non-pinned columns. Without a tableId the choice lasts for the page visit only."
        @layout="block"
        @example="table/options"
      />

      <Example
        @title="Persisted layout"
        @note="tableId stores order, hidden columns and widths per user in the preferences service and adds Reset columns to the menu. Reorder, hide or resize something, reload the page, and the layout is back."
        @layout="block"
        @example="table/persisted"
      />

      <Example
        @title="Card rows"
        @note="stacked turns each row into a card below the sm breakpoint; narrow the window to see it. The first column is the card title, each dispatched cell prints its column name as a label, an Actions cell wrapped in wu-table-actions moves to the first line, and wider screens keep the table."
        @layout="block"
        @example="table/stacked"
      />
    </Section>

    <Section @title="Sorting" @id="sorting">
      <Example
        @title="Client-side sort"
        @note="sortable turns headers into sort toggles on the loaded rows: ascending, then descending, then cleared. It sorts the raw field, so a formatted cell still orders by its value. Use onSort to sort on the server for paged lists."
        @layout="block"
        @example="table/sortable"
      />
    </Section>

    <Section @title="Selection and row click" @id="selection">
      <Example
        @title="Checkbox selection"
        @note="Passing onSelect adds a pinned checkbox column. The header checkbox selects or clears the loaded rows and shows the indeterminate state for a partial selection; rows already selected on other pages are kept."
        @layout="block"
        @example="table/selection"
      />

      <Example
        @title="Select on row click"
        @note="selectOnRowClick toggles the row from anywhere in it, except on controls. Choose it for bulk-action lists; it is ignored while the table is editable."
        @layout="block"
        @example="table/row-click-select"
      />

      <Example
        @title="Row click callback"
        @note="onRowClick opens a detail or navigates. Clicks on inputs, buttons, links and editors inside the row never fire it, and selection wins when both are set."
        @layout="block"
        @example="table/row-click"
      />
    </Section>

    <Section @title="Tree rows" @id="tree">
      <Example
        @title="Nested children"
        @note="tree nests rows that carry a children array and gives parents a collapse caret. The block receives depth, hasChildren and isCollapsed so a page can indent or badge parents. A row with isCollapsed: true starts closed."
        @layout="block"
        @example="table/tree"
      />
    </Section>

    <Section @title="Inline editing" @id="editing">
      <Example
        @title="Every editor type"
        @note="onCellEdit enables the editors declared on columns. Double-click Name for text, Units for a number, Company for a select that opens on the layer, and Owner for a search editor backed by an endpoint (it opens here; results need the API). Enter, Tab or blur commit text; picks commit at once; Escape cancels; Tab walks to the next editable cell."
        @layout="block"
        @example="table/editing"
      />

      <h3 class="woven-subtitle">Editing behavior</h3>
      <Table @kind="classes" @rows={{EDITING}} />
    </Section>

    <Section @title="Direction" @id="direction">
      <Example
        @title="Per-table RTL"
        @note="ember-table's math is left-to-right, so RTL mirrors the column order and swaps the pinned sides instead; cells read right-to-left and the table starts scrolled to the reading edge. dir overrides the page direction for one table; without it the html dir applies."
        @layout="block"
        @example="table/rtl"
      />
    </Section>

    <Section @title="With pagination" @id="pagination">
      <Example
        @title="Server-paged list"
        @note="The table shows one page of rows; Woven::Pagination under it drives page and limit in the demo's own state; in an app the route reloads the model. Sorting a paged list belongs on the server through onSort."
        @layout="block"
        @example="table/paged"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::DataTable" />
    </Section>

    <Section @title="Callbacks" @id="callbacks">
      <Table @kind="callbacks" @component="Woven::DataTable" />
    </Section>

    <Section @title="Classes and test hooks" @id="classes">
      <Table @kind="classes" @rows={{CLASSES}} />
      <h3 class="woven-subtitle">Test hooks</h3>
      <Table @kind="classes" @rows={{TEST_HOOKS}} />
    </Section>

    <Section @title="The look it extends" @id="raw">
      <Example
        @title="Raw wu-table markup"
        @note="The CSS kit wu-table on a plain HTML table, for static or tiny lists that do not need ember-table. DataTable puts the same classes on ember-table's table, so both render alike."
        @layout="block"
        @example="table/raw"
      />
      <Table @kind="classes" @rows={{RAW_CLASSES}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>ember-table renders a real table with thead and tbody; header and row checkboxes are labeled ("Select all rows", "Select row").</span></li>
        <li><span>A sortable header holds a wu-table-sort button, so sorting works from the keyboard; the sorted header carries aria-sort. Editing needs a pointer for the double-click, so keep an Edit action for keyboard users.</span></li>
        <li><span>The collapse caret in a tree is a native checkbox styled as an arrow, so it stays keyboard-operable.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Columns are reversed and isFixed sides swapped in RTL; resizing switches to fluid mode and the wrapper starts scrolled to the reading edge.</span></li>
        <li><span>The table element stays LTR while th and td set direction: rtl. The tree caret flips with a direction sign token.</span></li>
        <li><span>Raw wu-table alignment is logical, and the selected-row bar flips to the inline-start edge.</span></li>
      </ul>
    </Section>
  </Page>
</template>
