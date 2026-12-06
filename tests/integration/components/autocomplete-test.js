import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, fillIn, focus } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const FILTER = '[data-test-wu-dropdown-filter]';

function menu() {
  return document.querySelector('[data-test-wu-dropdown-menu]');
}

function labels() {
  return [...menu().querySelectorAll('[data-test-wu-dropdown-item]')].map(
    (el) => el.textContent.trim(),
  );
}

module('Integration | Component | woven/autocomplete', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.items = [
      { id: '1', name: 'Al Hafiz Shopping Mall' },
      { id: '2', name: 'Bay Tower' },
    ];
    this.startsWith = (options, term) =>
      options.filter((o) => o.label.toLowerCase().startsWith(term));
  });

  test('@options lists every item before anything is typed', async function (assert) {
    await render(hbs`<Woven::Autocomplete @options={{this.items}} />`);

    await focus(FILTER);

    assert.deepEqual(labels(), ['Al Hafiz Shopping Mall', 'Bay Tower']);
  });

  test('@filter replaces the built-in match for local options', async function (assert) {
    await render(
      hbs`<Woven::Autocomplete @options={{this.items}} @filter={{this.startsWith}} />`,
    );

    await fillIn(FILTER, 'bay');

    assert.deepEqual(labels(), ['Bay Tower']);
  });

  test('a local list still offers create and hands back the created item', async function (assert) {
    this.onCreate = async (term) => ({ id: '3', name: term });
    this.onSelect = (item) => (this.selected = item);
    await render(hbs`
      <Woven::Autocomplete
        @options={{this.items}}
        @onCreate={{this.onCreate}}
        @onSelect={{this.onSelect}}
      />
    `);

    await fillIn(FILTER, 'Marina Heights');
    const createRow = [
      ...menu().querySelectorAll('[data-test-wu-dropdown-item]'),
    ].find((el) => el.textContent.includes('Marina Heights'));
    await click(createRow);

    assert.deepEqual(this.selected, { id: '3', name: 'Marina Heights' });
  });

  test('@labelKey picks the record property shown as the label', async function (assert) {
    this.units = [
      { id: 'u1', code: 'A-101', name: 'ignored' },
      { id: 'u2', code: 'B-202', name: 'ignored' },
    ];
    await render(
      hbs`<Woven::Autocomplete @options={{this.units}} @labelKey="code" />`,
    );

    await focus(FILTER);

    assert.deepEqual(labels(), ['A-101', 'B-202']);
  });

  test('@value marks the selected record and @selectedName fills the input', async function (assert) {
    await render(hbs`
      <Woven::Autocomplete @options={{this.items}} @value="2" @selectedName="Bay Tower" />
    `);

    assert.dom(FILTER).hasValue('Bay Tower');
    await focus(FILTER);
    const checked = menu().querySelector('[aria-checked="true"]');
    assert.dom(checked).hasText('Bay Tower');
  });

  test('@selectedName labels a remote pick that is not in any list', async function (assert) {
    this.onSearch = async () => [];
    await render(hbs`
      <Woven::Autocomplete @value="9" @selectedName="Marina Heights" @onSearch={{this.onSearch}} />
    `);

    assert.dom(FILTER).hasValue('Marina Heights');
  });

  test('@placeholder reaches the input', async function (assert) {
    await render(
      hbs`<Woven::Autocomplete @options={{this.items}} @placeholder="Search buildings" />`,
    );

    assert.dom(FILTER).hasAttribute('placeholder', 'Search buildings');
  });

  test('@onSearch resolves records that are listed and selected as records', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return this.items;
    };
    this.onSelect = (item) => (this.selected = item);
    await render(hbs`
      <Woven::Autocomplete
        @searchDebounce={{0}}
        @onSearch={{this.onSearch}}
        @onSelect={{this.onSelect}}
      />
    `);

    await fillIn(FILTER, 'ba');
    assert.deepEqual(this.terms, ['ba']);
    assert.deepEqual(labels(), ['Al Hafiz Shopping Mall', 'Bay Tower']);

    await click(menu().querySelectorAll('[data-test-wu-dropdown-item]')[1]);
    assert.deepEqual(this.selected, { id: '2', name: 'Bay Tower' });
  });

  test('@minChars holds the remote search until enough characters are typed; 0 renders 2', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return [];
    };
    await render(hbs`
      <Woven::Autocomplete @minChars={{3}} @searchDebounce={{0}} @onSearch={{this.onSearch}} />
    `);

    await fillIn(FILTER, 'ba');
    assert.deepEqual(this.terms, [], 'two characters are not enough');
    await fillIn(FILTER, 'bay');
    assert.deepEqual(this.terms, ['bay']);

    this.terms = [];
    await render(hbs`
      <Woven::Autocomplete @minChars={{0}} @searchDebounce={{0}} @onSearch={{this.onSearch}} />
    `);
    await fillIn(FILTER, 'b');
    assert.deepEqual(this.terms, [], '0 falls back to 2');
  });

  test('@searchDebounce delays the remote search', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return [];
    };
    await render(hbs`
      <Woven::Autocomplete @searchDebounce={{200}} @onSearch={{this.onSearch}} />
    `);

    const start = Date.now();
    await fillIn(FILTER, 'bay');

    assert.deepEqual(this.terms, ['bay']);
    assert.ok(Date.now() - start >= 200, 'the search waited for the debounce');
  });

  test('@searchOnOpen searches with an empty term when the list opens', async function (assert) {
    this.terms = [];
    this.onSearch = async (term) => {
      this.terms.push(term);
      return this.items;
    };
    await render(hbs`
      <Woven::Autocomplete @searchOnOpen={{true}} @onSearch={{this.onSearch}} />
    `);

    await focus(FILTER);

    assert.deepEqual(this.terms, ['']);
    assert.deepEqual(labels(), ['Al Hafiz Shopping Mall', 'Bay Tower']);
  });

  test('@promptText shows before a remote search and @emptyText after an empty one', async function (assert) {
    this.onSearch = async () => [];
    await render(hbs`
      <Woven::Autocomplete
        @searchDebounce={{0}}
        @promptText="Start typing a tenant"
        @emptyText="No tenant matches"
        @onSearch={{this.onSearch}}
      />
    `);

    await focus(FILTER);
    assert.dom(menu()).hasText('Start typing a tenant');

    await fillIn(FILTER, 'zzz');
    assert.dom(menu()).hasText('No tenant matches');
  });

  test('@size reaches the input wrapper', async function (assert) {
    await render(hbs`
      <Woven::Autocomplete @options={{this.items}} @size="xl" class="large" />
      <Woven::Autocomplete @options={{this.items}} @size="xs" class="small" />
    `);

    assert.dom('.large .wu-input-affix').hasClass('lg');
    assert.dom('.small .wu-input-affix').hasClass('sm');
  });

  test('@disabled disables the input', async function (assert) {
    await render(
      hbs`<Woven::Autocomplete @options={{this.items}} @disabled={{true}} />`,
    );

    assert.dom(FILTER).isDisabled();
  });

  test('@status, @invalid and @valid reach the input', async function (assert) {
    await render(hbs`
      <Woven::Autocomplete @options={{this.items}} @status="warning" class="warn" />
      <Woven::Autocomplete @options={{this.items}} @invalid={{true}} class="bad" />
      <Woven::Autocomplete @options={{this.items}} @valid={{true}} class="good" />
    `);

    assert.dom(`.warn ${FILTER}`).hasAttribute('data-wu-status', 'warning');
    assert.dom(`.warn ${FILTER}`).doesNotHaveAttribute('aria-invalid');
    assert.dom(`.bad ${FILTER}`).hasAttribute('data-wu-status', 'error');
    assert.dom(`.bad ${FILTER}`).hasAttribute('aria-invalid', 'true');
    assert.dom(`.good ${FILTER}`).hasAttribute('data-wu-status', 'success');
  });

  test('@onClear fires when the input is emptied', async function (assert) {
    let cleared = 0;
    this.onClear = () => cleared++;
    await render(hbs`
      <Woven::Autocomplete
        @options={{this.items}}
        @value="2"
        @selectedName="Bay Tower"
        @onClear={{this.onClear}}
      />
    `);

    await fillIn(FILTER, '');

    assert.strictEqual(cleared, 1);
  });
});
