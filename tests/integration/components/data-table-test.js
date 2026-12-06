import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  doubleClick,
  fillIn,
  focus,
  render,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import Service from '@ember/service';
import CellText from '@wovenui/ember/components/cell/text';
import CellTag from '@wovenui/ember/components/cell/tag';

module('Integration | Component | woven/data-table', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.columns = [{ name: 'Name', valuePath: 'name' }];
    this.rows = [
      { id: '1', name: 'Live', status: 'COMPLETED' },
      { id: '2', name: 'Dead', status: 'CANCELLED' },
    ];
  });

  const rowClasses = (element) =>
    Array.from(element.querySelectorAll('tbody tr')).map((tr) => tr.className);

  test('renders without a getRowClass at all', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );

    assert.strictEqual(this.element.querySelectorAll('tbody tr').length, 2);
  });

  test('a function is asked per row', async function (assert) {
    this.getRowClass = (row) => (row.status === 'CANCELLED' ? 'is-muted' : '');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @getRowClass={{this.getRowClass}} />`,
    );

    const classes = rowClasses(this.element);
    assert.notOk(classes[0].includes('is-muted'), 'live row is not muted');
    assert.ok(classes[1].includes('is-muted'), 'cancelled row is muted');
  });

  test('a string applies to every row', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @getRowClass="is-muted" />`,
    );

    for (const className of rowClasses(this.element)) {
      assert.ok(className.includes('is-muted'));
    }
  });

  // A non-callable must never reach the call site: one throw there takes the
  // whole table down, not just the row.
  test('anything else is ignored instead of breaking the render', async function (assert) {
    this.notCallable = 42;

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @getRowClass={{this.notCallable}} />`,
    );

    assert.strictEqual(
      this.element.querySelectorAll('tbody tr').length,
      2,
      'the table still renders',
    );
  });

  test('a function returning nothing does not print undefined', async function (assert) {
    this.getRowClass = () => undefined;

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @getRowClass={{this.getRowClass}} />`,
    );

    for (const className of rowClasses(this.element)) {
      assert.notOk(className.includes('undefined'));
    }
  });

  test('renders the kit wu-table grammar on ember-table', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );

    assert.dom('.data-table table').hasClass('wu-table');
    assert.dom('.data-table .ember-table-overflow').hasClass('wu-table-scroll');
  });

  test('rows are hoverable by default and opt out with @hoverable={{false}}', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );
    assert.dom('.data-table table').hasClass('hover');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @hoverable={{false}} />`,
    );
    assert.dom('.data-table table').doesNotHaveClass('hover');
  });

  test('@stickyHeader adds the sticky header modifier', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );
    assert.dom('.data-table').doesNotHaveClass('data-table--sticky-header');
    assert.dom('.data-table table').doesNotHaveClass('sticky-header');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @stickyHeader={{true}} />`,
    );
    assert.dom('.data-table').hasClass('data-table--sticky-header');
    assert.dom('.data-table table').hasClass('sticky-header');
  });

  test('@stacked adds the kit stacked modifier', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );
    assert.dom('.data-table').doesNotHaveClass('data-table--stacked');
    assert.dom('.data-table table').doesNotHaveClass('stacked');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @stacked={{true}} />`,
    );
    assert.dom('.data-table').hasClass('data-table--stacked');
    assert.dom('.data-table table').hasClass('stacked');
  });

  test('a cell the block leaves blank has an empty wrapper, so stacked rows hide it', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @stacked={{true}} />`,
    );
    assert.dom('tbody .data-table__cell:empty').exists();
  });

  test('@label names the scroll region and makes it focusable', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );
    assert.dom('.wu-table-scroll').doesNotHaveAttribute('role');
    assert.dom('.wu-table-scroll').doesNotHaveAttribute('tabindex');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @label="Invoices" />`,
    );
    assert.dom('.wu-table-scroll').hasAttribute('role', 'region');
    assert.dom('.wu-table-scroll').hasAria('label', 'Invoices');
    assert.dom('.wu-table-scroll').hasAttribute('tabindex', '0');
  });

  test('numeric columns use wu-table-num on header and cells', async function (assert) {
    this.columns = [
      { name: 'Name', valuePath: 'name' },
      { name: 'Units', valuePath: 'units', numeric: true },
    ];
    this.rows = [{ id: '1', name: 'A', units: 3 }];

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );

    const headers = this.element.querySelectorAll('thead th');
    const cells = this.element.querySelectorAll('tbody tr td');
    assert.notOk(headers[0].classList.contains('wu-table-num'));
    assert.ok(headers[1].classList.contains('wu-table-num'));
    assert.notOk(cells[0].classList.contains('wu-table-num'));
    assert.ok(cells[1].classList.contains('wu-table-num'));
  });

  test('a sortable header is a wu-table-sort button and reports aria-sort', async function (assert) {
    this.rows = [
      { id: '1', name: 'Beta' },
      { id: '2', name: 'Alpha' },
    ];

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @sortable={{true}} />`,
    );

    assert.dom('thead th').doesNotHaveAttribute('aria-sort');
    assert.dom('[data-test-data-table-sort="name"]').hasClass('wu-table-sort');

    await click('[data-test-data-table-sort="name"]');
    assert.dom('thead th').hasAttribute('aria-sort', 'ascending');

    await click('[data-test-data-table-sort="name"]');
    assert.dom('thead th').hasAttribute('aria-sort', 'descending');
    assert
      .dom('[data-test-data-table-sort="name"]')
      .isFocused('focus stays on the sort button after the header rebuilds');
  });

  test('the checkbox column is the kit wu-table-select cell', async function (assert) {
    this.selection = [this.rows[0]];
    this.onSelect = () => {};

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @selection={{this.selection}} @onSelect={{this.onSelect}} />`,
    );

    assert.dom('thead th.wu-table-select').exists({ count: 1 });
    assert.dom('tbody td.wu-table-select').exists({ count: 2 });
    assert
      .dom('[data-test-data-table-row="1"] td.wu-table-select input')
      .isChecked();
    assert
      .dom('[data-test-data-table-row="2"] td.wu-table-select input')
      .isNotChecked();
  });

  test('a saved layout keeps pinned columns at their edges and places new columns in line', async function (assert) {
    this.owner.register(
      'service:woven-storage',
      class extends Service {
        get() {
          return { order: ['id', 'email', 'name'], hidden: [], widths: {} };
        }
        set() {}
        remove() {}
      },
    );
    this.columns = [
      { name: 'Name', valuePath: 'name', isFixed: 'left' },
      { name: 'Email', valuePath: 'email' },
      { name: 'Added by', valuePath: 'createdBy' },
      { name: 'Actions', valuePath: 'id', isFixed: 'right' },
    ];

    await render(hbs`
      <Woven::DataTable
        @columns={{this.columns}}
        @rows={{this.rows}}
        @pinColumns={{true}}
        @tableId="layout-test"
      />
    `);

    const headers = Array.from(this.element.querySelectorAll('thead th')).map(
      (th) => th.textContent.trim(),
    );
    assert.deepEqual(headers, ['Name', 'Email', 'Added by', 'Actions']);
  });

  module('column options', function (hooks) {
    hooks.beforeEach(function () {
      this.columns = [
        { name: 'Name', valuePath: 'name' },
        { name: 'Status', valuePath: 'status' },
      ];
    });

    const headers = (element) =>
      Array.from(element.querySelectorAll('thead th')).map((th) =>
        th.textContent.trim(),
      );

    test('the Options trigger renders inside the table shell by default', async function (assert) {
      await render(hbs`
        <Woven::DataTable
          @columns={{this.columns}}
          @rows={{this.rows}}
          @showOptions={{true}}
        />
      `);

      assert
        .dom('.data-table-shell__toolbar [data-test-data-table-options]')
        .exists();
    });

    test('@optionsTarget renders the trigger into that element and still toggles columns', async function (assert) {
      await render(hbs`
        <div id="table-options-slot" data-test-slot></div>
        <Woven::DataTable
          @columns={{this.columns}}
          @rows={{this.rows}}
          @showOptions={{true}}
          @optionsTarget="table-options-slot"
        />
      `);

      assert.dom('[data-test-slot] [data-test-data-table-options]').exists();
      assert.dom('.data-table-shell__toolbar').doesNotExist();
      assert.dom('[data-test-data-table-options]').exists({ count: 1 });

      await click('[data-test-data-table-options]');
      // The popover panel lives on the body-level layer, outside the test root.
      await click(
        document.querySelector(
          '[data-test-data-table-column-toggle="status"] input',
        ),
      );

      assert.deepEqual(headers(this.element), ['Name']);
    });

    test('a missing @optionsTarget element falls back to the shell', async function (assert) {
      await render(hbs`
        <Woven::DataTable
          @columns={{this.columns}}
          @rows={{this.rows}}
          @showOptions={{true}}
          @optionsTarget="no-such-element"
        />
      `);

      assert
        .dom('.data-table-shell__toolbar [data-test-data-table-options]')
        .exists();
    });

    test('an @optionsTarget element registered after the table still receives the trigger', async function (assert) {
      this.set('host', null);
      this.setHost = (element) => this.set('host', element);
      await render(hbs`
        <Woven::DataTable
          @columns={{this.columns}}
          @rows={{this.rows}}
          @showOptions={{true}}
          @optionsTarget={{this.host}}
        />
        <div data-test-late-slot {{did-insert this.setHost}}></div>
      `);

      assert
        .dom('[data-test-late-slot] [data-test-data-table-options]')
        .exists();
      assert.dom('.data-table-shell__toolbar').doesNotExist();
      assert.dom('[data-test-data-table-options]').exists({ count: 1 });
    });
  });

  module('column.cell', function () {
    test('a column with a cell renders that component', async function (assert) {
      this.columns = [
        { name: 'Name', valuePath: 'name', cell: CellText },
        {
          name: 'Status',
          valuePath: 'status',
          cell: CellTag,
          cellArgs: { variant: 'success' },
        },
      ];
      this.rows = [{ id: '1', name: 'Ada', status: '' }];
      await render(
        hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
      );

      assert.dom('tbody [data-test-wu-cell-text]').hasText('Ada');
      assert.dom('tbody [data-test-wu-cell-empty]').exists({ count: 1 });
    });

    test('a dispatched cell gets the stacked label unless the column skips it', async function (assert) {
      this.columns = [
        {
          name: 'Name',
          valuePath: 'name',
          cell: CellText,
          stackedLabel: false,
        },
        { name: 'Email', valuePath: 'email', cell: CellText },
      ];
      this.rows = [{ id: '1', name: 'Ada', email: 'ada@example.com' }];
      await render(
        hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
      );

      assert.dom('tbody .wu-table-label').exists({ count: 1 });
      assert.dom('tbody .wu-table-label').hasText('Email');
    });

    test('a blank value in a stacked table renders the label and the kit empty marker', async function (assert) {
      this.columns = [
        { name: 'Name', valuePath: 'name' },
        { name: 'Email', valuePath: 'email', cell: CellText },
      ];
      this.rows = [{ id: '1', name: 'Ada', email: null }];
      await render(
        hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @stacked={{true}} />`,
      );

      const parts = [
        ...this.element.querySelectorAll('tbody td:last-child .data-table__cell > *'),
      ].map((el) => el.className);
      assert.deepEqual(parts, ['wu-table-label', 'text-muted wu-table-empty']);
    });

    test('cellArgs reach the cell through @column', async function (assert) {
      this.columns = [
        {
          name: 'Status',
          valuePath: 'status',
          cell: CellTag,
          cellArgs: { variant: 'success' },
        },
      ];
      this.rows = [{ id: '1', status: 'Active' }];
      await render(
        hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
      );

      assert.dom('tbody [data-test-wu-cell-tag]').hasText('Active');
    });

    test('columns without a cell still yield to the block', async function (assert) {
      this.columns = [
        { name: 'Name', valuePath: 'name', cell: CellText },
        { name: 'Email', valuePath: 'email' },
      ];
      this.rows = [{ id: '1', name: 'Ada', email: 'ada@example.com' }];
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} as |cell|>
          <span data-test-yielded={{cell.key}}>{{cell.value}}</span>
        </Woven::DataTable>
      `);

      assert.dom('[data-test-yielded="email"]').hasText('ada@example.com');
      assert.dom('[data-test-yielded="name"]').doesNotExist();
      assert.dom('tbody [data-test-wu-cell-text]').hasText('Ada');
    });
  });

  // data-table-options: the column picker; its popover panel mounts on the body-level layer.
  module('data-table-options', function (hooks) {
    const TRIGGER = '[data-test-data-table-options]';
    const toggleFor = (key) => `[data-test-data-table-column-toggle="${key}"]`;
    const headers = (element) =>
      Array.from(element.querySelectorAll('thead th')).map((th) =>
        th.textContent.trim(),
      );

    hooks.beforeEach(function () {
      this.columns = [
        { name: 'Name', valuePath: 'name' },
        { name: 'Status', valuePath: 'status' },
      ];
    });

    test('data-table-options: no picker without @showOptions', async function (assert) {
      await render(
        hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
      );

      assert.dom(TRIGGER).doesNotExist();
    });

    test('data-table-options: no picker when every column is pinned', async function (assert) {
      this.columns = [{ name: 'Name', valuePath: 'name', isFixed: 'left' }];
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @pinColumns={{true}} @showOptions={{true}} />
      `);

      assert.dom(TRIGGER).doesNotExist();
    });

    test('data-table-options: the trigger is a subtle md button with the sliders icon', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} />
      `);

      assert.dom(TRIGGER).hasAttribute('class', 'wu-btn subtle');
      assert.dom(TRIGGER).hasText('Table options');
      assert.dom(`${TRIGGER} [data-test-wu-button-icon] i.ph.ph-sliders-horizontal`).exists();
    });

    test('data-table-options: @optionsSize reaches the trigger', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @optionsSize="sm" />
      `);
      assert.dom(TRIGGER).hasClass('sm');

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @optionsSize="xl" />
      `);
      assert.dom(TRIGGER).hasClass('lg');
    });

    test('data-table-options: the panel is closed until the trigger is clicked', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} />
      `);

      assert.dom('[data-test-data-table-columns]', document.body).doesNotExist();

      await click(TRIGGER);

      assert.dom('[data-test-data-table-columns]', document.body).exists();
    });

    test('data-table-options: the panel is titled Columns and lists one checked item per column', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} />
      `);
      await click(TRIGGER);

      assert.dom('[data-test-wu-popover-title]', document.body).hasText('Columns');
      assert
        .dom('[data-test-data-table-columns]', document.body)
        .hasClass('data-table-options');
      assert
        .dom('[data-test-data-table-columns] [data-test-wu-checkbox]', document.body)
        .exists({ count: 2 });
      for (const [key, name] of [['name', 'Name'], ['status', 'Status']]) {
        assert.dom(toggleFor(key), document.body).hasClass('wu-dropdown-item');
        assert.dom(`${toggleFor(key)} .wu-checkbox-label`, document.body).hasText(name);
        assert.dom(`${toggleFor(key)} input`, document.body).isChecked();
      }
    });

    test('data-table-options: pinned columns are left out of the list', async function (assert) {
      this.columns = [
        { name: 'Name', valuePath: 'name', isFixed: 'left' },
        { name: 'Status', valuePath: 'status' },
      ];
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @pinColumns={{true}} @showOptions={{true}} />
      `);
      await click(TRIGGER);

      assert.dom(toggleFor('name'), document.body).doesNotExist();
      assert.dom(toggleFor('status'), document.body).exists();
    });

    test('data-table-options: a toggle hides its column, unchecks, and shows it again', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} />
      `);
      await click(TRIGGER);

      await click(document.querySelector(`${toggleFor('status')} input`));
      assert.deepEqual(headers(this.element), ['Name']);
      assert.dom(`${toggleFor('status')} input`, document.body).isNotChecked();

      await click(document.querySelector(`${toggleFor('status')} input`));
      assert.deepEqual(headers(this.element), ['Name', 'Status']);
      assert.dom(`${toggleFor('status')} input`, document.body).isChecked();
    });

    test('data-table-options: no reset item or separator without @tableId', async function (assert) {
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} />
      `);
      await click(TRIGGER);

      assert.dom('[data-test-data-table-reset]', document.body).doesNotExist();
      assert
        .dom('[data-test-wu-popover-body] .wu-dropdown-separator', document.body)
        .doesNotExist();
    });

    test('data-table-options: with @tableId a reset item restores the columns and clears the saved layout', async function (assert) {
      const removed = [];
      this.owner.register(
        'service:woven-storage',
        class extends Service {
          get() {
            return null;
          }
          set() {}
          remove(key) {
            removed.push(key);
          }
        },
      );
      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @tableId="options-test" />
      `);
      await click(TRIGGER);

      assert
        .dom('[data-test-wu-popover-body] hr.wu-dropdown-separator', document.body)
        .exists();
      assert.dom('[data-test-data-table-reset]', document.body).hasClass('wu-dropdown-item');
      assert.dom('[data-test-data-table-reset]', document.body).hasAttribute('type', 'button');
      assert
        .dom('[data-test-data-table-reset] .wu-dropdown-icon', document.body)
        .hasAttribute('aria-hidden', 'true');
      assert
        .dom('[data-test-data-table-reset] .wu-dropdown-icon i.ph.ph-arrow-counter-clockwise', document.body)
        .exists();
      assert
        .dom('[data-test-data-table-reset] .wu-dropdown-label', document.body)
        .hasText('Reset columns');

      await click(document.querySelector(`${toggleFor('status')} input`));
      assert.deepEqual(headers(this.element), ['Name']);

      await click(document.querySelector('[data-test-data-table-reset]'));

      assert.deepEqual(headers(this.element), ['Name', 'Status']);
      assert.deepEqual(removed, ['table-options-test']);
    });
  });

  test('@reorderable marks the headers reorderable for ember-table', async function (assert) {
    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @reorderable={{true}} />`,
    );
    assert.dom('thead th').hasClass('is-reorderable');

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} />`,
    );
    assert.dom('thead th').doesNotHaveClass('is-reorderable');
  });

  test('@selectOnRowClick toggles the clicked row through @onSelect', async function (assert) {
    const calls = [];
    this.selection = [];
    this.onSelect = (rows) => calls.push(rows.map((row) => row.id));

    await render(hbs`
      <Woven::DataTable
        @columns={{this.columns}}
        @rows={{this.rows}}
        @selection={{this.selection}}
        @selectOnRowClick={{true}}
        @onSelect={{this.onSelect}}
      />
    `);

    assert.dom('.data-table').hasClass('data-table--row-click');
    await click('[data-test-data-table-row="2"] td:last-child');

    assert.deepEqual(calls, [['2']]);
  });

  test('without @selectOnRowClick a row click does not select', async function (assert) {
    const calls = [];
    this.onSelect = (rows) => calls.push(rows);

    await render(hbs`
      <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onSelect={{this.onSelect}} />
    `);
    await click('[data-test-data-table-row="2"] td:last-child');

    assert.deepEqual(calls, []);
  });

  test('@tree nests children and a row with isCollapsed starts closed', async function (assert) {
    this.treeRows = [
      { id: 'p', name: 'Parent', children: [{ id: 'c', name: 'Child' }] },
      {
        id: 'q',
        name: 'Closed',
        isCollapsed: true,
        children: [{ id: 'd', name: 'Hidden' }],
      },
    ];

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.treeRows}} @tree={{true}} />`,
    );

    assert.dom('.data-table').hasClass('data-table--tree');
    assert.dom('[data-test-data-table-row="c"]').hasAttribute('data-wu-child', 'true');
    assert.dom('[data-test-data-table-row="p"]').doesNotHaveAttribute('data-wu-child');
    assert.dom('[data-test-data-table-row="d"]').doesNotExist('collapsed children stay hidden');
  });

  test('@dir="rtl" mirrors the column order and marks the table', async function (assert) {
    this.columns = [
      { name: 'Name', valuePath: 'name' },
      { name: 'Status', valuePath: 'status' },
    ];

    await render(
      hbs`<Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @dir="rtl" />`,
    );

    assert.dom('.data-table-shell').hasAttribute('dir', 'rtl');
    assert.dom('.data-table').hasClass('data-table--rtl');
    const headers = Array.from(this.element.querySelectorAll('thead th')).map(
      (th) => th.textContent.trim(),
    );
    assert.deepEqual(headers, ['Status', 'Name']);
  });

  test('@onRowClick gets the row and the event, but not for a click on a control', async function (assert) {
    const calls = [];
    this.onRowClick = (row, event) => calls.push([row.id, event.type]);
    this.onSelect = () => {};

    await render(hbs`
      <Woven::DataTable
        @columns={{this.columns}}
        @rows={{this.rows}}
        @onSelect={{this.onSelect}}
        @onRowClick={{this.onRowClick}}
      />
    `);

    await click('[data-test-data-table-row="1"] td:last-child');
    await click('[data-test-data-table-row="2"] [data-test-data-table-select-row]');

    assert.deepEqual(calls, [['1', 'click']]);
  });

  test('@onSort reports the sorts on each header click', async function (assert) {
    const calls = [];
    this.onSort = (sorts) => calls.push(sorts);

    await render(hbs`
      <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @sortable={{true}} @onSort={{this.onSort}} />
    `);

    await click('[data-test-data-table-sort="name"]');
    await click('[data-test-data-table-sort="name"]');
    await click('[data-test-data-table-sort="name"]');

    assert.deepEqual(calls, [
      [{ valuePath: 'name', isAscending: true }],
      [{ valuePath: 'name', isAscending: false }],
      [],
    ]);
  });

  test('@onCellEdit opens the editor on double click and reports a changed value', async function (assert) {
    const calls = [];
    this.columns = [{ name: 'Name', valuePath: 'name', editable: 'text' }];
    this.onCellEdit = (row, key, value) => calls.push([row.id, key, value]);

    await render(hbs`
      <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.onCellEdit}} as |cell|>
        {{cell.value}}
      </Woven::DataTable>
    `);

    const cell = '[data-test-data-table-row="1"] .data-table__cell';
    assert.dom(cell).hasAttribute('data-wu-editable', 'true');

    await doubleClick(cell);
    assert.dom('[data-test-data-table-editor="name"] input').hasValue('Live');
    await triggerKeyEvent('[data-test-data-table-editor="name"] input', 'keydown', 'Enter');
    assert.deepEqual(calls, [], 'an unchanged value is not reported');

    await doubleClick(cell);
    await fillIn('[data-test-data-table-editor="name"] input', 'Running');
    await triggerKeyEvent('[data-test-data-table-editor="name"] input', 'keydown', 'Enter');

    assert.deepEqual(calls, [['1', 'name', 'Running']]);
    assert.dom('[data-test-data-table-editor="name"]').doesNotExist('the editor closes');
  });

  module('layout, selection and editing', function (hooks) {
    hooks.beforeEach(function () {
      this.saved = [];
      const saved = this.saved;
      this.layout = null;
      const context = this;
      this.owner.register(
        'service:woven-storage',
        class extends Service {
          get() {
            return context.layout;
          }
          set(key, value) {
            saved.push([key, JSON.parse(JSON.stringify(value))]);
          }
          remove() {}
        },
      );
    });

    const headerTexts = (element) =>
      Array.from(element.querySelectorAll('thead th')).map((th) =>
        th.textContent.trim(),
      );

    // Drags like a pointer, in steps, so the gesture library sees a pan.
    async function drag(element, fromX, toX, y) {
      const at = (clientX) => ({ clientX, clientY: y, button: 0 });
      await triggerEvent(element, 'pointerdown', at(fromX));
      let current = fromX;
      for (let steps = 5; steps > 0; steps--) {
        await triggerEvent(element, 'pointermove', at(current));
        current = current + (toX - current) / steps;
      }
      await triggerEvent(element, 'pointermove', at(toX));
      await triggerEvent(element, 'pointerup', at(toX));
    }

    test('a saved layout restores hidden columns, ignores bad widths, and a reorder keeps the hidden slot', async function (assert) {
      this.layout = {
        order: ['name', 'status', 'email'],
        hidden: ['email', 'gone'],
        widths: { name: 300, status: 'wide', gone: 50 },
      };
      this.columns = [
        { name: 'Name', valuePath: 'name' },
        { name: 'Status', valuePath: 'status' },
        { name: 'Email', valuePath: 'email' },
      ];

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @reorderable={{true}} @tableId="units" />
      `);
      assert.deepEqual(headerTexts(this.element), ['Name', 'Status']);

      const [nameHeader, statusHeader] = this.element.querySelectorAll('thead th');
      const from = nameHeader.getBoundingClientRect();
      const to = statusHeader.getBoundingClientRect();
      const y = (from.top + from.bottom) / 2;
      const startX = (from.left + from.right) / 2;
      await drag(nameHeader, startX - 20, startX + (to.left - from.left), y);

      assert.deepEqual(headerTexts(this.element), ['Status', 'Name']);
      const [key, value] = this.saved.at(-1);
      assert.strictEqual(key, 'table-units');
      assert.deepEqual(value.order, ['status', 'name', 'email']);
      assert.deepEqual(value.hidden, ['email']);
    });

    test('resizing a column saves its new width', async function (assert) {
      this.columns = [
        { name: 'Name', valuePath: 'name', width: 150 },
        { name: 'Status', valuePath: 'status', width: 150 },
      ];

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @tableId="sized" />
      `);

      const handle = this.element.querySelector('thead th [data-test-resize-handle]');
      const box = handle.getBoundingClientRect();
      const startX = (box.left + box.right) / 2;
      await drag(handle, startX, startX + 80, (box.top + box.bottom) / 2);

      const [key, value] = this.saved.at(-1);
      assert.strictEqual(key, 'table-sized');
      assert.strictEqual(typeof value.widths.name, 'number');
      assert.true(value.widths.name > 150, 'the dragged column grew');
    });

    test('a row checkbox deselects a selected row and the header checkbox selects the page', async function (assert) {
      const calls = [];
      this.selection = [this.rows[0]];
      this.onSelect = (rows) => calls.push(rows.map((row) => row.id));

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @selection={{this.selection}} @onSelect={{this.onSelect}} />
      `);

      await click('[data-test-data-table-row="1"] [data-test-data-table-select-row]');
      await click('[data-test-data-table-select-all]');

      assert.deepEqual(calls, [[], ['1', '2']]);
    });

    test('Enter on a sort button does not sort a second time on keyup', async function (assert) {
      const calls = [];
      this.onSort = (sorts) => calls.push(sorts);

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @sortable={{true}} @onSort={{this.onSort}} />
      `);
      await triggerKeyEvent('[data-test-data-table-sort="name"]', 'keyup', 'Enter');

      assert.deepEqual(calls, []);
    });

    test('a number editor reports numbers, an emptied cell reports null, and Escape cancels', async function (assert) {
      const calls = [];
      this.rows = [{ id: '1', age: 5 }];
      this.columns = [{ name: 'Age', valuePath: 'age', editable: 'number' }];
      this.onCellEdit = (row, key, value) => calls.push([row.id, key, value]);

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.onCellEdit}} as |cell|>
          {{cell.value}}
        </Woven::DataTable>
      `);
      const cell = '[data-test-data-table-row="1"] .data-table__cell';
      const input = '[data-test-data-table-editor="age"] input';

      await doubleClick(cell);
      assert.dom(input).hasAttribute('type', 'number');
      await fillIn(input, '7');
      await triggerKeyEvent(input, 'keydown', 'Enter');

      await doubleClick(cell);
      await fillIn(input, '');
      await triggerKeyEvent(input, 'keydown', 'Enter');

      await doubleClick(cell);
      await fillIn(input, '9');
      await triggerKeyEvent(input, 'keydown', 'Escape');

      assert.deepEqual(calls, [
        ['1', 'age', 7],
        ['1', 'age', null],
      ]);
      assert.dom('[data-test-data-table-editor="age"]').doesNotExist('Escape closes the editor');
    });

    test('Tab and Shift+Tab move the editor through editable cells across rows', async function (assert) {
      const calls = [];
      this.rows = [
        { id: '1', name: 'Live', age: 5 },
        { id: '2', name: 'Dead', age: 6 },
      ];
      this.columns = [
        { name: 'Name', valuePath: 'name', editable: 'text' },
        { name: 'Age', valuePath: 'age', editable: 'number' },
      ];
      this.onCellEdit = (row, key, value) => calls.push([row.id, key, value]);

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.onCellEdit}} as |cell|>
          {{cell.value}}
        </Woven::DataTable>
      `);
      const editorRow = () =>
        this.element
          .querySelector('[data-test-data-table-editor]')
          ?.closest('[data-test-data-table-row]');
      const where = () => {
        const editor = this.element.querySelector('[data-test-data-table-editor]');
        return editor
          ? `${editorRow().getAttribute('data-test-data-table-row')}:${editor.dataset.key}`
          : null;
      };
      const input = () => this.element.querySelector('[data-test-data-table-editor] input');

      await doubleClick('[data-test-data-table-row="1"] .data-table__cell');
      await fillIn(input(), 'Running');
      await triggerKeyEvent(input(), 'keydown', 'Tab');
      assert.strictEqual(where(), '1:age', 'Tab commits and moves to the next cell');

      await triggerKeyEvent(input(), 'keydown', 'Tab');
      assert.strictEqual(where(), '2:name', 'past the last column it wraps to the next row');

      await triggerKeyEvent(input(), 'keydown', 'Tab', { shiftKey: true });
      assert.strictEqual(where(), '1:age', 'Shift+Tab wraps back to the previous row');

      await triggerKeyEvent(input(), 'keydown', 'Tab');
      await triggerKeyEvent(input(), 'keydown', 'Tab');
      assert.strictEqual(where(), '2:age');
      await triggerKeyEvent(input(), 'keydown', 'Tab');
      assert.strictEqual(where(), null, 'Tab on the last cell closes the editor');

      assert.deepEqual(calls, [['1', 'name', 'Running']]);
    });

    test('a select editor commits on pick, cancels on Tab, and stays open while focus is in its menu', async function (assert) {
      const calls = [];
      this.columns = [
        { name: 'Name', valuePath: 'name', editable: 'text' },
        {
          name: 'Status',
          valuePath: 'status',
          editable: 'select',
          options: ['COMPLETED', 'CANCELLED'],
        },
      ];
      this.onCellEdit = (row, key, value) => calls.push([row.id, key, value]);

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.onCellEdit}} as |cell|>
          {{cell.value}}
        </Woven::DataTable>
        <button type="button" data-test-outside>Outside</button>
      `);
      const statusCell = '[data-test-data-table-row="1"] td:nth-child(2) .data-table__cell';
      const input = '[data-test-data-table-editor="status"] input';
      const option = (label) =>
        [...document.querySelectorAll('[data-test-wu-dropdown-item]')].find(
          (el) => el.textContent.trim() === label,
        );

      await doubleClick(statusCell);
      await focus(input);
      assert.ok(option('CANCELLED'), 'the editor opens its menu');
      await triggerEvent(input, 'focusout', { relatedTarget: option('CANCELLED') });
      assert.dom('[data-test-data-table-editor="status"]').exists('focus in the hosted menu keeps the editor');

      await click(option('CANCELLED'));
      assert.deepEqual(calls, [['1', 'status', 'CANCELLED']]);
      assert.dom('[data-test-data-table-editor="status"]').doesNotExist();

      await doubleClick(statusCell);
      await triggerKeyEvent(input, 'keydown', 'Tab');
      assert.dom('[data-test-data-table-row="2"] [data-test-data-table-editor="name"]').exists('Tab moves on to the next row');

      await blur('[data-test-data-table-editor="name"] input', document.querySelector('[data-test-outside]'));
      assert.dom('[data-test-data-table-editor]').doesNotExist('focus leaving a text editor commits and closes it');

      await doubleClick(statusCell);
      await blur(input, document.querySelector('[data-test-outside]'));
      assert.dom('[data-test-data-table-editor]').doesNotExist('focus leaving a select editor cancels it');

      assert.deepEqual(calls, [['1', 'status', 'CANCELLED']], 'nothing else was reported');
    });

    test('a search editor shows the current label and commits the picked record', async function (assert) {
      const calls = [];
      this.rows = [
        { id: '1', owner: { id: 'u1', name: 'Ann' } },
        { id: '2', owner: 'Bob' },
      ];
      this.columns = [
        {
          name: 'Owner',
          valuePath: 'owner',
          editable: 'search',
          onSearch: async () => [{ id: 'u2', name: 'Cara' }],
        },
      ];
      this.onCellEdit = (row, key, value) => calls.push([row.id, key, value]);

      await render(hbs`
        <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @onCellEdit={{this.onCellEdit}} as |cell|>
          {{if cell.value.name cell.value.name cell.value}}
        </Woven::DataTable>
        <button type="button" data-test-outside>Outside</button>
      `);
      const input = '[data-test-data-table-editor="owner"] input';
      const shown = () => {
        const el = this.element.querySelector(input);
        return [el.value, el.getAttribute('placeholder')];
      };

      await doubleClick('[data-test-data-table-row="2"] .data-table__cell');
      assert.true(shown().includes('Bob'), 'a string cell shows as is');
      await blur(input, document.querySelector('[data-test-outside]'));

      await doubleClick('[data-test-data-table-row="1"] .data-table__cell');
      assert.true(shown().includes('Ann'), 'an object cell shows its label key');

      await fillIn(input, 'Ca');
      await waitUntil(() => document.querySelector('[data-test-wu-dropdown-item]'));
      await click(document.querySelector('[data-test-wu-dropdown-item]'));

      assert.deepEqual(calls, [['1', 'owner', { id: 'u2', name: 'Cara' }]]);
    });
  });
});
