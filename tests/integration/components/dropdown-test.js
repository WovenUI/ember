import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  render,
  click,
  fillIn,
  focus,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const OPTIONS = [
  { value: 'a', label: 'Alpha' },
  { value: 'b', label: 'Beta' },
  { value: 'c', label: 'Gamma' },
];

function menu() {
  return document.querySelector('[data-test-wu-dropdown-menu]');
}

module('Integration | Component | woven/dropdown', function (hooks) {
  setupRenderingTest(hooks);

  // The test container is scaled down by default, which would distort every
  // rectangle this suite measures.
  hooks.beforeEach(function () {
    this.container = document.getElementById('ember-testing');
    this.containerTransform = this.container.style.transform;
    this.containerWidth = this.container.style.width;
    this.container.style.transform = 'none';
    this.container.style.width = '100%';
    this.options = OPTIONS;
    this.selected = null;
    this.onSelect = (value) => {
      this.selected = value;
    };
  });

  hooks.afterEach(async function () {
    this.container.style.transform = this.containerTransform;
    this.container.style.width = this.containerWidth;
    document.documentElement.removeAttribute('dir');
    await settled();
  });

  test('the open menu is hosted outside a clipping ancestor and sits under the trigger', async function (assert) {
    await render(hbs`
      <div style="overflow: hidden; width: 240px; height: 48px;" data-test-clip>
        <Woven::Dropdown
          @options={{this.options}}
          @placeholder="Pick"
          @onSelect={{this.onSelect}}
        />
      </div>
    `);

    assert.notOk(menu(), 'menu is not mounted while closed');

    await click('[data-test-wu-dropdown-trigger]');
    const open = menu();
    assert.ok(open, 'menu mounts on open');
    assert.notOk(
      open.closest('[data-test-clip]'),
      'menu is not a descendant of the clipping box',
    );
    assert.ok(open.closest('.wu-layer'), 'menu is hosted on .wu-layer');
    assert.strictEqual(getComputedStyle(open).position, 'fixed');
    assert.strictEqual(open.dataset.placement, 'bottom');

    const trigger = document
      .querySelector('[data-test-wu-dropdown-trigger]')
      .getBoundingClientRect();
    const box = open.getBoundingClientRect();
    assert.ok(box.top >= trigger.bottom, 'menu opens below the trigger');
    assert.ok(
      Math.abs(box.left - trigger.left) < 1,
      'inline-start edges meet in LTR',
    );
    assert.ok(
      box.right <= window.innerWidth,
      'menu stays inside the viewport width',
    );
    assert.ok(
      box.bottom <= window.innerHeight,
      'menu stays inside the viewport height',
    );
  });

  test('RTL aligns the menu to the trigger end edge and mirrors the direction', async function (assert) {
    document.documentElement.setAttribute('dir', 'rtl');
    await render(hbs`
      <Woven::Dropdown
        @options={{this.options}}
        @placeholder="Pick"
        @onSelect={{this.onSelect}}
      />
    `);

    await click('[data-test-wu-dropdown-trigger]');
    const open = menu();
    const trigger = document
      .querySelector('[data-test-wu-dropdown-trigger]')
      .getBoundingClientRect();
    const box = open.getBoundingClientRect();
    assert.ok(
      Math.abs(box.right - trigger.right) < 1,
      'inline-start edges meet in RTL',
    );
    assert.strictEqual(open.getAttribute('dir'), 'rtl');
  });

  test('selecting an item reports the value, closes and returns focus to the trigger', async function (assert) {
    await render(hbs`
      <Woven::Dropdown
        @options={{this.options}}
        @placeholder="Pick"
        @onSelect={{this.onSelect}}
      />
    `);

    await click('[data-test-wu-dropdown-trigger]');
    const items = menu().querySelectorAll('[data-test-wu-dropdown-item]');
    assert.strictEqual(items.length, 3);
    items[1].focus();
    await click(items[1]);

    assert.strictEqual(this.selected, 'b');
    assert.notOk(menu(), 'menu unmounts after select');
    assert.strictEqual(
      document.activeElement,
      document.querySelector('[data-test-wu-dropdown-trigger]'),
      'focus returns to the trigger',
    );
  });

  test('a menu block yields its own items, runs onOpen and closes after an item handler', async function (assert) {
    this.opened = 0;
    this.onOpen = () => (this.opened += 1);
    this.picked = [];
    this.pick = (value) => this.picked.push(value);
    this.mark = () => this.picked.push('mark');
    await render(hbs`
      <Woven::Dropdown @onOpen={{this.onOpen}}>
        <:trigger as |toggle|>
          <button type="button" data-test-trigger {{on "click" toggle}}>Menu</button>
        </:trigger>
        <:menu>
          <button type="button" data-test-mark {{on "click" this.mark}}>Mark</button>
          <button type="button" class="wu-dropdown-item" role="menuitem" data-test-first {{on "click" (fn this.pick "a")}}>A</button>
          <button type="button" class="wu-dropdown-item" role="menuitem" data-test-second {{on "click" (fn this.pick "b")}}>B</button>
        </:menu>
      </Woven::Dropdown>
    `);

    await click('[data-test-trigger]');
    assert.strictEqual(this.opened, 1, 'onOpen runs on open');
    assert.dom(menu()).hasAttribute('role', 'menu');

    await triggerKeyEvent('[data-test-trigger]', 'keydown', 'ArrowDown');
    assert.strictEqual(
      document.activeElement,
      menu().querySelector('[data-test-first]'),
      'arrows move focus to the items',
    );
    await triggerKeyEvent(menu(), 'keydown', 'ArrowUp');
    assert.strictEqual(
      document.activeElement,
      menu().querySelector('[data-test-second]'),
      'arrows wrap',
    );

    await click(menu().querySelector('[data-test-mark]'));
    assert.ok(menu(), 'a plain button inside the menu keeps it open');

    await click(menu().querySelector('[data-test-second]'));
    assert.deepEqual(this.picked, ['mark', 'b'], 'item handlers run');
    assert.notOk(menu(), 'a menu item click closes the menu');
  });

  test('Escape closes the menu without reaching document listeners', async function (assert) {
    let reachedDocument = false;
    const spy = (event) => {
      if (event.key === 'Escape') reachedDocument = true;
    };
    document.addEventListener('keydown', spy);

    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @placeholder="Pick" />
    `);
    await click('[data-test-wu-dropdown-trigger]');
    assert.ok(menu());

    await triggerKeyEvent(menu(), 'keydown', 'Escape');
    assert.notOk(menu(), 'Escape closes the menu');
    assert.false(reachedDocument, 'Escape is stopped at the menu');

    document.removeEventListener('keydown', spy);
  });

  test('Escape with focus off the trigger closes only the menu and returns focus', async function (assert) {
    let reachedDocument = false;
    const spy = (event) => {
      if (event.key === 'Escape') reachedDocument = true;
    };
    document.addEventListener('keydown', spy);

    await render(hbs`
      <input type="radio" name="pick" data-test-radio />
      <Woven::Dropdown @options={{this.options}} @placeholder="Pick" />
    `);
    await click('[data-test-wu-dropdown-trigger]');
    await focus('[data-test-radio]');
    assert.ok(menu(), 'the menu stays open with focus elsewhere');

    const event = new KeyboardEvent('keydown', {
      key: 'Escape',
      bubbles: true,
      cancelable: true,
    });
    document.querySelector('[data-test-radio]').dispatchEvent(event);
    await settled();
    assert.notOk(menu(), 'Escape closes the menu');
    assert.true(event.defaultPrevented, 'no dialog cancel follows');
    assert.false(reachedDocument, 'Escape stops before any dialog listener');
    assert
      .dom('[data-test-wu-dropdown-trigger]')
      .isFocused('focus returns to the trigger');

    document.removeEventListener('keydown', spy);
  });

  test('searchOnOpen loads results on open and pins the current pick on top', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return [
        { value: 'a', label: 'Alpha' },
        { value: 'b', label: 'Beta' },
      ];
    };
    await render(hbs`
      <Woven::Dropdown
        @filterable={{true}}
        @remote={{true}}
        @searchOnOpen={{true}}
        @searchDebounce={{0}}
        @value="x"
        @selectedLabel="Picked"
        @placeholder="Search"
        @onSearch={{this.onSearch}}
        @onSelect={{this.onSelect}}
      />
    `);

    await focus('[data-test-wu-dropdown-filter]');

    assert.deepEqual(this.terms, [''], 'an empty search runs on open');
    const input = document.querySelector('[data-test-wu-dropdown-filter]');
    assert.strictEqual(input.value, '', 'the input is ready for typing');
    assert.strictEqual(
      input.placeholder,
      'Picked',
      'the current pick shows faded',
    );

    const items = menu().querySelectorAll('[data-test-wu-dropdown-item]');
    assert.deepEqual(
      [...items].map((i) => i.textContent.trim()),
      ['Picked', 'Alpha', 'Beta'],
    );
    assert.dom(items[0]).hasAttribute('aria-checked', 'true');

    await click(items[0]);
    assert.strictEqual(
      this.selected,
      null,
      'the current pick is not re-selected',
    );
    assert.notOk(menu(), 'picking the current value closes the menu');
    assert.strictEqual(
      document.activeElement,
      input,
      'the input keeps focus after a pick',
    );

    await click(input);
    assert.ok(menu(), 'a click on the focused input opens the menu again');
  });

  test('searchOnOpen ticks the current pick in place when the results hold it', async function (assert) {
    this.onSearch = async () => [
      { value: 'a', label: 'Alpha' },
      { value: 'b', label: 'Beta' },
    ];
    await render(hbs`
      <Woven::Dropdown
        @filterable={{true}}
        @remote={{true}}
        @searchOnOpen={{true}}
        @value="b"
        @selectedLabel="Beta"
        @onSearch={{this.onSearch}}
      />
    `);

    await focus('[data-test-wu-dropdown-filter]');

    const items = menu().querySelectorAll('[data-test-wu-dropdown-item]');
    assert.strictEqual(items.length, 2, 'no duplicate row');
    assert.dom(items[1]).hasAttribute('aria-checked', 'true');
  });

  test('a remote dropdown without searchOnOpen waits for typing', async function (assert) {
    let searched = false;
    this.onSearch = async () => {
      searched = true;
      return [];
    };
    await render(hbs`
      <Woven::Dropdown
        @filterable={{true}}
        @remote={{true}}
        @value="x"
        @selectedLabel="Picked"
        @promptText="Type to search"
        @onSearch={{this.onSearch}}
      />
    `);

    await focus('[data-test-wu-dropdown-filter]');

    assert.false(searched);
    assert.dom(menu()).hasText('Type to search');
  });

  test('searchOnOpen fetches the first page once while typed terms always search', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return [{ value: 'a', label: 'Alpha' }];
    };
    await render(hbs`
      <Woven::Dropdown
        @filterable={{true}}
        @remote={{true}}
        @searchOnOpen={{true}}
        @searchDebounce={{0}}
        @onSearch={{this.onSearch}}
      />
    `);

    await focus('[data-test-wu-dropdown-filter]');
    await triggerKeyEvent(menu(), 'keydown', 'Escape');
    await blur('[data-test-wu-dropdown-filter]');
    await focus('[data-test-wu-dropdown-filter]');
    assert.dom(menu()).hasText('Alpha', 'the cached page is shown again');
    await fillIn('[data-test-wu-dropdown-filter]', 'al');
    await fillIn('[data-test-wu-dropdown-filter]', 'alp');

    assert.deepEqual(this.terms, ['', 'al', 'alp']);
  });

  test('closing during a remote search does not leave the menu searching', async function (assert) {
    let release;
    this.onSearch = () =>
      new Promise((resolve) => {
        release = resolve;
      });
    await render(hbs`
      <Woven::Dropdown
        @filterable={{true}}
        @remote={{true}}
        @minChars={{2}}
        @searchDebounce={{0}}
        @promptText="Type to search"
        @onSearch={{this.onSearch}}
      />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'ab');
    await waitUntil(() => release);
    assert.dom(menu()).hasText('Searching...');

    await triggerKeyEvent(menu(), 'keydown', 'Escape');
    release([]);
    await settled();

    await blur('[data-test-wu-dropdown-filter]');
    await focus('[data-test-wu-dropdown-filter]');
    assert.dom(menu()).hasText('Type to search');
  });

  test('a long selected label truncates inside its container and keeps the full text in title', async function (assert) {
    const label = 'QA2 Vendor Plumbing (PLUMBING, STRUCTURAL, CLEANING)';
    this.longOptions = [{ value: 'v', label }, ...OPTIONS];
    await render(hbs`
      <div style="inline-size: 160px" data-test-box>
        <Woven::Dropdown @align="start" @options={{this.longOptions}} @value="v" />
      </div>
    `);

    const trigger = document.querySelector('[data-test-wu-dropdown-trigger]');
    const value = trigger.querySelector('[data-test-wu-dropdown-value]');
    const box = document
      .querySelector('[data-test-box]')
      .getBoundingClientRect();

    assert.dom(trigger).hasAttribute('title', label);
    assert.dom(value).hasClass('wu-dropdown-value').hasText(label);
    assert.strictEqual(getComputedStyle(value).textOverflow, 'ellipsis');
    assert.ok(value.scrollWidth > value.clientWidth, 'label is clipped');
    assert.ok(
      trigger.getBoundingClientRect().right <= box.right + 0.5,
      'trigger stays inside its container',
    );

    await click(trigger);
    assert
      .dom(menu().querySelector('[data-test-wu-dropdown-item]'))
      .hasAttribute('title', label);
  });

  test('the trigger has no title until something is selected', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @placeholder="Pick" />`,
    );
    assert.dom('[data-test-wu-dropdown-trigger]').doesNotHaveAttribute('title');
  });

  test('@ariaLabel names the trigger button, not the wrapper', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @ariaLabel="Status" />`,
    );
    assert
      .dom('[data-test-wu-dropdown-trigger]')
      .hasAttribute('aria-label', 'Status');
    assert.dom('[data-test-wu-dropdown]').doesNotHaveAttribute('aria-label');
  });

  test('an empty-valued "All" option sets no trigger title', async function (assert) {
    this.allOptions = [{ value: '', label: 'All Statuses' }, ...OPTIONS];
    await render(
      hbs`<Woven::Dropdown @options={{this.allOptions}} @value="" />`,
    );
    assert.dom('[data-test-wu-dropdown-value]').hasText('All Statuses');
    assert.dom('[data-test-wu-dropdown-trigger]').doesNotHaveAttribute('title');
  });

  test('the trigger is a kit select button and keyboard highlight uses aria-selected', async function (assert) {
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @placeholder="Pick" @size="xs" @status="error" />
    `);

    const trigger = document.querySelector('[data-test-wu-dropdown-trigger]');
    assert.dom(trigger).hasClass('wu-select').hasClass('sm');
    assert.dom(trigger).hasAttribute('aria-invalid', 'true');
    assert
      .dom('[data-test-wu-dropdown-value]')
      .hasAttribute('data-placeholder');

    await click(trigger);
    assert.dom(menu()).hasClass('wu-autocomplete-list');
    assert.ok(
      menu().parentElement.matches('.wu-layer > .wu-autocomplete'),
      'the list is a child of .wu-autocomplete, where the kit animates it',
    );
    await triggerKeyEvent(trigger, 'keydown', 'ArrowDown');
    await triggerKeyEvent(trigger, 'keydown', 'ArrowDown');

    const options = menu().querySelectorAll('.wu-autocomplete-option');
    assert.dom(options[1]).hasAttribute('aria-selected', 'true');
    assert.dom(options[0]).hasAttribute('aria-selected', 'false');
    assert.dom(trigger).hasAttribute('aria-activedescendant', options[1].id);
  });

  test('aria-controls names the listbox only while it exists, and search mode has one combobox', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @placeholder="Pick" />`,
    );
    const trigger = document.querySelector('[data-test-wu-dropdown-trigger]');
    assert.dom(trigger).hasAttribute('role', 'combobox');
    assert
      .dom(trigger)
      .doesNotHaveAttribute('aria-controls', 'closed: no listbox to point at');
    await click(trigger);
    const listbox = menu().querySelector('[role="listbox"]');
    assert.dom(trigger).hasAttribute('aria-controls', listbox.id);
    await click(trigger);

    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @searchThreshold={{1}} />`,
    );
    const searchTrigger = document.querySelector(
      '[data-test-wu-dropdown-trigger]',
    );
    await click(searchTrigger);
    assert.dom(searchTrigger).doesNotHaveAttribute('role');
    assert.dom(searchTrigger).doesNotHaveAttribute('aria-controls');
    assert.strictEqual(
      document.querySelectorAll('[role="combobox"]').length,
      1,
      'only the search input is a combobox',
    );
    assert
      .dom('[data-test-wu-dropdown-search]', document.body)
      .hasAttribute(
        'aria-controls',
        menu().querySelector('[role="listbox"]').id,
      );
  });

  test('a filterable input points aria-controls at the listbox only while it is open', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @filterable={{true}} />`,
    );
    assert
      .dom('[data-test-wu-dropdown-filter]')
      .doesNotHaveAttribute('aria-controls');
  });

  test('a custom trigger renders a kit action menu with menu items', async function (assert) {
    this.actions = [
      { value: 'edit', label: 'Edit' },
      { separator: true },
      { value: 'delete', label: 'Delete', danger: true },
    ];
    await render(hbs`
      <Woven::Dropdown @options={{this.actions}} @onSelect={{this.onSelect}}>
        <:trigger as |toggle|>
          <button type="button" data-test-actions {{on "click" toggle}}>More</button>
        </:trigger>
      </Woven::Dropdown>
    `);

    await click('[data-test-actions]');
    assert.dom(menu()).hasClass('wu-dropdown').hasAttribute('role', 'menu');
    assert.dom(menu()).hasAttribute('popover', 'manual');
    assert.true(
      menu().matches(':popover-open'),
      'shown so kit open styles apply',
    );
    assert.strictEqual(
      menu().querySelectorAll('hr.wu-dropdown-separator').length,
      1,
    );
    const items = menu().querySelectorAll('.wu-dropdown-item[role="menuitem"]');
    assert.strictEqual(items.length, 2);
    assert.dom(items[1]).hasClass('danger');

    await click(items[1]);
    assert.strictEqual(this.selected, 'delete');
  });

  test('with no options and no search the panel is the kit empty message', async function (assert) {
    this.none = [];
    await render(
      hbs`<Woven::Dropdown @options={{this.none}} @emptyText="Nothing here" />`,
    );

    await click('[data-test-wu-dropdown-trigger]');
    assert
      .dom(menu())
      .hasClass('wu-autocomplete-empty')
      .hasAttribute('role', 'status')
      .hasText('Nothing here');
    assert.ok(menu().parentElement.matches('.wu-autocomplete'));
  });

  test('@placement up opens the menu above the trigger and end aligns its end edge', async function (assert) {
    await render(hbs`
      <div style="padding-block-start: 320px; inline-size: 240px">
        <Woven::Dropdown @options={{this.options}} @placement="up" />
      </div>
    `);

    await click('[data-test-wu-dropdown-trigger]');
    let trigger = document
      .querySelector('[data-test-wu-dropdown-trigger]')
      .getBoundingClientRect();
    assert.strictEqual(menu().dataset.placement, 'top');
    assert.ok(menu().getBoundingClientRect().bottom <= trigger.top, 'menu sits above');

    await render(hbs`
      <div style="margin-inline-start: 400px; inline-size: 320px">
        <Woven::Dropdown @options={{this.options}} @placement="end" />
      </div>
    `);

    await click('[data-test-wu-dropdown-trigger]');
    trigger = document
      .querySelector('[data-test-wu-dropdown-trigger]')
      .getBoundingClientRect();
    assert.strictEqual(menu().dataset.placement, 'bottom');
    assert.ok(
      Math.abs(menu().getBoundingClientRect().right - trigger.right) < 1,
      'end edges meet',
    );
  });

  test('@optionsAlign sets the menu text alignment; unknown values set none', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @optionsAlign="center" />`,
    );
    await click('[data-test-wu-dropdown-trigger]');
    assert.dom(menu()).hasAttribute('data-wu-options-align', 'center');

    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @optionsAlign="middle" />`,
    );
    await click('[data-test-wu-dropdown-trigger]');
    assert.dom(menu()).doesNotHaveAttribute('data-wu-options-align');
  });

  test('@disabled disables the trigger and the keyboard cannot open it', async function (assert) {
    await render(
      hbs`<Woven::Dropdown @options={{this.options}} @disabled={{true}} />`,
    );

    assert.dom('[data-test-wu-dropdown-trigger]').isDisabled();
    await triggerKeyEvent('[data-test-wu-dropdown]', 'keydown', 'ArrowDown');
    assert.notOk(menu(), 'the menu stays closed');
  });

  test('@invalid and @valid alias error and success on the trigger', async function (assert) {
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @invalid={{true}} class="bad" />
      <Woven::Dropdown @options={{this.options}} @valid={{true}} class="good" />
    `);

    assert
      .dom('.bad [data-test-wu-dropdown-trigger]')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('data-wu-status', 'error');
    assert
      .dom('.good [data-test-wu-dropdown-trigger]')
      .hasAttribute('data-wu-status', 'success')
      .doesNotHaveAttribute('aria-invalid');
  });

  test('@searchable false hides the in-menu search and @searchPlaceholder labels it', async function (assert) {
    this.many = 'abcdefghij'.split('').map((l) => ({ value: l, label: `Item ${l}` }));
    await render(hbs`
      <Woven::Dropdown @options={{this.many}} @searchPlaceholder="Find a unit" />
    `);
    await click('[data-test-wu-dropdown-trigger]');
    assert
      .dom('[data-test-wu-dropdown-search]', document.body)
      .hasAttribute('placeholder', 'Find a unit');

    await render(hbs`
      <Woven::Dropdown @options={{this.many}} @searchable={{false}} />
    `);
    await click('[data-test-wu-dropdown-trigger]');
    assert.ok(menu(), 'the menu is open');
    assert.dom('[data-test-wu-dropdown-search]', document.body).doesNotExist();
  });

  test('@filter replaces the built-in match', async function (assert) {
    const terms = [];
    this.startsWith = (options, term) => {
      terms.push(term);
      return options.filter((o) => o.label.toLowerCase().startsWith(term));
    };
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @filterable={{true}} @filter={{this.startsWith}} />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'a');

    assert.deepEqual(terms, ['a']);
    const labels = [...menu().querySelectorAll('[data-test-wu-dropdown-item]')].map(
      (el) => el.textContent.trim(),
    );
    assert.deepEqual(labels, ['Alpha'], 'Gamma contains an a but does not start with one');
  });

  test('@allowCreate offers an Add row and @onCreate selects the created option', async function (assert) {
    const terms = [];
    const picks = [];
    this.onCreate = async (term) => {
      terms.push(term);
      return { value: 'd', label: term };
    };
    this.pick = (value, option) => picks.push([value, option]);
    await render(hbs`
      <Woven::Dropdown
        @options={{this.options}}
        @filterable={{true}}
        @allowCreate={{true}}
        @onCreate={{this.onCreate}}
        @onSelect={{this.pick}}
      />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'beta');
    assert.notOk(
      menu().textContent.includes('Add "beta"'),
      'no create row for an existing label',
    );

    await fillIn('[data-test-wu-dropdown-filter]', 'Delta');
    const createRow = [
      ...menu().querySelectorAll('[data-test-wu-dropdown-item]'),
    ].find((el) => el.textContent.trim() === 'Add "Delta"');
    assert.ok(createRow, 'the create row is offered');
    await click(createRow);

    assert.deepEqual(terms, ['Delta']);
    assert.deepEqual(picks, [['d', { value: 'd', label: 'Delta' }]]);
  });

  test('@onClear fires when the filter input clear button is pressed', async function (assert) {
    let cleared = 0;
    this.onClear = () => cleared++;
    await render(hbs`
      <Woven::Dropdown
        @options={{this.options}}
        @filterable={{true}}
        @value="b"
        @onClear={{this.onClear}}
      />
    `);

    assert.dom('[data-test-wu-dropdown-filter]').hasValue('Beta');
    await click('[data-test-wu-input-clear]');

    assert.strictEqual(cleared, 1);
  });

  test('a click outside closes the open menu', async function (assert) {
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} />
      <button type="button" data-test-outside>Outside</button>
    `);

    await click('[data-test-wu-dropdown-trigger]');
    assert.ok(menu(), 'open');
    await click('[data-test-outside]');

    assert.notOk(menu(), 'closed by the outside click');
  });

  test('options of one group stay together under one heading', async function (assert) {
    this.grouped = [
      { value: 'a', label: 'Alpha', group: 'One' },
      { value: 'b', label: 'Beta', group: 'Two' },
      { value: 'c', label: 'Gamma', group: 'One' },
    ];
    await render(hbs`<Woven::Dropdown @options={{this.grouped}} />`);
    await click('[data-test-wu-dropdown-trigger]');

    const rows = [
      ...menu().querySelectorAll('.wu-dropdown-group, [data-test-wu-dropdown-item]'),
    ].map((el) => el.textContent.trim());
    assert.deepEqual(rows, ['One', 'Alpha', 'Gamma', 'Two', 'Beta']);
  });

  test('a disabled option cannot be picked', async function (assert) {
    this.withDisabled = [
      { value: 'a', label: 'Alpha' },
      { value: 'b', label: 'Beta', disabled: true },
    ];
    await render(hbs`
      <Woven::Dropdown @options={{this.withDisabled}} @onSelect={{this.onSelect}} />
    `);
    await click('[data-test-wu-dropdown-trigger]');
    const beta = menu().querySelectorAll('[data-test-wu-dropdown-item]')[1];
    assert.dom(beta).hasAttribute('aria-disabled', 'true');

    await click(beta);

    assert.strictEqual(this.selected, null);
    assert.ok(menu(), 'the menu stays open');
  });

  test('ArrowUp from the first option wraps to the last, Enter picks it and Tab closes the menu', async function (assert) {
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @onSelect={{this.onSelect}} />
    `);
    const trigger = '[data-test-wu-dropdown-trigger]';

    await click(trigger);
    await triggerKeyEvent(trigger, 'keydown', 'ArrowDown');
    await triggerKeyEvent(trigger, 'keydown', 'ArrowUp');
    const options = menu().querySelectorAll('[data-test-wu-dropdown-item]');
    assert.dom(options[2]).hasAttribute('aria-selected', 'true');
    await triggerKeyEvent(trigger, 'keydown', 'Enter');

    assert.strictEqual(this.selected, 'c');
    assert.notOk(menu());

    await click(trigger);
    await triggerKeyEvent(trigger, 'keydown', 'Tab');
    assert.notOk(menu(), 'Tab closes the menu');
  });

  test('ArrowDown in an action menu moves focus onto the item', async function (assert) {
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @onSelect={{this.onSelect}}>
        <:trigger as |toggle|>
          <button type="button" data-test-actions {{on "click" toggle}}>More</button>
        </:trigger>
      </Woven::Dropdown>
    `);

    await click('[data-test-actions]');
    await triggerKeyEvent('[data-test-actions]', 'keydown', 'ArrowDown');

    assert.strictEqual(
      document.activeElement,
      menu().querySelectorAll('[data-test-wu-dropdown-item]')[0],
    );
  });

  test('a highlight scheduled just before the menu closes is dropped', async function (assert) {
    await render(hbs`<Woven::Dropdown @options={{this.options}} />`);
    const trigger = '[data-test-wu-dropdown-trigger]';
    await click(trigger);

    const down = triggerKeyEvent(trigger, 'keydown', 'ArrowDown');
    await triggerKeyEvent(trigger, 'keydown', 'Tab');
    await down;
    await settled();

    assert.notOk(menu(), 'closed, and the deferred scroll found no option');
  });

  test('Tab closes a menu block', async function (assert) {
    await render(hbs`
      <Woven::Dropdown>
        <:trigger as |toggle|>
          <button type="button" data-test-actions {{on "click" toggle}}>More</button>
        </:trigger>
        <:menu>
          <button type="button" role="menuitem" class="wu-dropdown-item">Edit</button>
        </:menu>
      </Woven::Dropdown>
    `);

    await click('[data-test-actions]');
    assert.ok(menu());
    await triggerKeyEvent(menu(), 'keydown', 'Tab');

    assert.notOk(menu());
  });

  test('@onCreate resolving null closes the menu without selecting', async function (assert) {
    const picks = [];
    this.onCreate = async () => null;
    this.pick = (value) => picks.push(value);
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @filterable={{true}} @allowCreate={{true}} @onCreate={{this.onCreate}} @onSelect={{this.pick}} />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'Delta');
    await click(document.querySelector('[data-test-wu-dropdown-create]'));
    await waitUntil(() => !menu());

    assert.deepEqual(picks, []);
  });

  test('a create that resolves after the dropdown is gone selects nothing', async function (assert) {
    const picks = [];
    let resolve;
    this.onCreate = () => new Promise((done) => (resolve = done));
    this.pick = (value) => picks.push(value);
    this.show = true;
    await render(hbs`
      {{#if this.show}}
        <Woven::Dropdown @options={{this.options}} @filterable={{true}} @allowCreate={{true}} @onCreate={{this.onCreate}} @onSelect={{this.pick}} />
      {{/if}}
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'Delta');
    await click(document.querySelector('[data-test-wu-dropdown-create]'));
    this.set('show', false);
    await settled();
    resolve({ value: 'd', label: 'Delta' });
    await settled();
    await Promise.resolve();

    assert.deepEqual(picks, []);
  });

  test('a second activation of the Add row before it re-renders starts no second create', async function (assert) {
    const terms = [];
    let resolve;
    this.onCreate = (term) => {
      terms.push(term);
      return new Promise((done) => (resolve = done));
    };
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @filterable={{true}} @allowCreate={{true}} @onCreate={{this.onCreate}} />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'Delta');
    const createRow = document.querySelector('[data-test-wu-dropdown-create]');
    createRow.click();
    createRow.click();
    await settled();
    assert.deepEqual(terms, ['Delta'], 'only the first activation calls @onCreate');

    resolve({ value: 'd', label: 'Delta' });
    await settled();
  });

  test('with @minChars 0 an empty term renders no create row', async function (assert) {
    const terms = [];
    this.onCreate = async (term) => terms.push(term);
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @filterable={{true}} @allowCreate={{true}} @minChars={{0}} @onCreate={{this.onCreate}} />
    `);

    await focus('[data-test-wu-dropdown-filter]');
    assert.ok(menu(), 'the menu is open');
    assert.dom('[data-test-wu-dropdown-create]', document.body).doesNotExist('no empty Add row');

    await fillIn('[data-test-wu-dropdown-filter]', '   ');
    assert.dom('[data-test-wu-dropdown-create]', document.body).doesNotExist('spaces are not a term');

    await fillIn('[data-test-wu-dropdown-filter]', 'D');
    assert.dom('[data-test-wu-dropdown-create]', document.body).hasText('Add "D"', 'one typed letter offers the row');
    assert.deepEqual(terms, []);
  });

  test('ArrowUp with nothing highlighted lands on the last option', async function (assert) {
    await render(hbs`<Woven::Dropdown @options={{this.options}} />`);
    const trigger = '[data-test-wu-dropdown-trigger]';

    await click(trigger);
    await triggerKeyEvent(trigger, 'keydown', 'ArrowUp');
    const options = menu().querySelectorAll('[data-test-wu-dropdown-item]');
    assert.dom(options[2]).hasAttribute('aria-selected', 'true');
    assert.dom(options[1]).hasAttribute('aria-selected', 'false');
  });

  test('arrow keys skip disabled options in both directions', async function (assert) {
    this.withDisabled = [
      { value: 'a', label: 'Alpha' },
      { value: 'b', label: 'Beta', disabled: true },
      { value: 'c', label: 'Gamma' },
      { value: 'd', label: 'Delta', disabled: true },
    ];
    await render(hbs`<Woven::Dropdown @options={{this.withDisabled}} />`);
    const trigger = '[data-test-wu-dropdown-trigger]';
    const highlighted = () =>
      menu().querySelector('[aria-selected="true"]')?.textContent.trim();

    await click(trigger);
    await triggerKeyEvent(trigger, 'keydown', 'ArrowUp');
    assert.strictEqual(highlighted(), 'Gamma', 'up from nothing skips the disabled last row');
    await triggerKeyEvent(trigger, 'keydown', 'ArrowUp');
    assert.strictEqual(highlighted(), 'Alpha', 'up skips Beta');
    await triggerKeyEvent(trigger, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Gamma', 'down skips Beta');
    await triggerKeyEvent(trigger, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Alpha', 'down skips Delta and wraps');
  });

  test('Enter on an option or the Add row keeps focus on the filter input', async function (assert) {
    const picks = [];
    this.pick = (value) => picks.push(value);
    this.onCreate = async (term) => ({ value: 'new', label: term });
    await render(hbs`
      <Woven::Dropdown @options={{this.options}} @filterable={{true}} @allowCreate={{true}} @onCreate={{this.onCreate}} @onSelect={{this.pick}} />
    `);
    const filter = '[data-test-wu-dropdown-filter]';
    const input = document.querySelector(filter);

    await fillIn(filter, 'Gamma');
    await triggerKeyEvent(filter, 'keydown', 'ArrowDown');
    await triggerKeyEvent(filter, 'keydown', 'Enter');
    assert.deepEqual(picks, ['c']);
    assert.notOk(menu(), 'the pick closed the menu');
    assert.strictEqual(document.activeElement, input, 'focus stays on the input');

    await fillIn(filter, 'Omega');
    await triggerKeyEvent(filter, 'keydown', 'ArrowDown');
    await triggerKeyEvent(filter, 'keydown', 'Enter');
    await waitUntil(() => !menu());
    assert.deepEqual(picks, ['c', 'new']);
    assert.strictEqual(document.activeElement, input, 'focus stays on the input after a create');
  });

  test('a rejected remote search shows the empty text', async function (assert) {
    this.onSearch = () => Promise.reject(new Error('offline'));
    await render(hbs`
      <Woven::Dropdown @filterable={{true}} @remote={{true}} @searchDebounce={{0}} @onSearch={{this.onSearch}} />
    `);

    await fillIn('[data-test-wu-dropdown-filter]', 'ab');
    await waitUntil(() => menu()?.textContent.includes('No results found'));

    assert.dom('[data-test-wu-dropdown-item]', document.body).doesNotExist();
  });

  test('a focus event on an already open filter input does not load the first page again', async function (assert) {
    const terms = [];
    this.onSearch = (term) => {
      terms.push(term);
      return new Promise(() => {});
    };
    await render(hbs`
      <Woven::Dropdown @filterable={{true}} @remote={{true}} @searchOnOpen={{true}} @onSearch={{this.onSearch}} />
    `);

    await focus('[data-test-wu-dropdown-filter]');
    assert.ok(menu(), 'focus opens the menu');
    await triggerEvent('[data-test-wu-dropdown-filter]', 'focus');

    assert.deepEqual(terms, [''], 'the first page was requested once');
  });
});
