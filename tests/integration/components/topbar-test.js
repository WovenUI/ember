import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TOPBAR = '[data-test-wu-topbar]';
const TOGGLE = '[data-test-wu-topbar-toggle]';
const END = '.wu-topbar-end';

module('Integration | Component | woven/topbar', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a header with the kit topbar class and an end group', async function (assert) {
    await render(hbs`<Woven::Topbar />`);

    assert.strictEqual(this.element.querySelector(TOPBAR).tagName, 'HEADER');
    assert.dom(TOPBAR).hasAttribute('class', 'wu-topbar');
    assert.dom(`${TOPBAR} > ${END}`).exists();
  });

  test('@sticky adds pinned, both ways', async function (assert) {
    await render(hbs`<Woven::Topbar @sticky={{true}} />`);
    assert.dom(TOPBAR).hasAttribute('class', 'wu-topbar pinned');

    await render(hbs`<Woven::Topbar @sticky={{false}} />`);
    assert.dom(TOPBAR).hasAttribute('class', 'wu-topbar');
  });

  test('no navigation toggle without @onToggle', async function (assert) {
    await render(hbs`<Woven::Topbar />`);

    assert.dom(TOGGLE).doesNotExist();
  });

  test('@onToggle renders a labeled quiet icon button hidden from md up', async function (assert) {
    this.onToggle = () => {};
    await render(hbs`<Woven::Topbar @onToggle={{this.onToggle}} />`);

    assert.dom(TOGGLE).hasAttribute('type', 'button');
    assert.dom(TOGGLE).hasAttribute('aria-label', 'Toggle navigation');
    assert.dom(TOGGLE).hasAttribute('class', 'wu-btn quiet icon hidden@md');
    assert.dom(TOGGLE).hasText('☰');
  });

  test('clicking the toggle calls @onToggle with no arguments', async function (assert) {
    const calls = [];
    this.onToggle = (...args) => calls.push(args);
    await render(hbs`<Woven::Topbar @onToggle={{this.onToggle}} />`);

    await click(TOGGLE);
    await click(TOGGLE);

    assert.deepEqual(calls, [[], []]);
  });

  test('@brand renders the kit brand part as a span', async function (assert) {
    await render(hbs`<Woven::Topbar @brand="Acme" />`);

    assert.dom(`span.wu-topbar-brand`).hasText('Acme');
  });

  test('no brand part without @brand or a brand block', async function (assert) {
    await render(hbs`<Woven::Topbar />`);

    assert.dom('.wu-topbar-brand').doesNotExist();
  });

  test('the brand block wins over @brand and renders in a div', async function (assert) {
    await render(hbs`
      <Woven::Topbar @brand="Ignored">
        <:brand><img alt="Acme logo" data-test-logo /></:brand>
      </Woven::Topbar>
    `);

    assert.dom('.wu-topbar-brand').exists({ count: 1 });
    assert.dom('div.wu-topbar-brand [data-test-logo]').exists();
    assert.dom(TOPBAR).doesNotIncludeText('Ignored');
  });

  test('the search block renders between the brand and the end group', async function (assert) {
    await render(hbs`
      <Woven::Topbar @brand="Acme">
        <:search><input type="search" aria-label="Search" data-test-search /></:search>
      </Woven::Topbar>
    `);

    const children = Array.from(this.element.querySelector(TOPBAR).children);
    const search = this.element.querySelector('[data-test-search]');
    assert.strictEqual(children.indexOf(search), 1);
    assert.dom(`${END} [data-test-search]`).doesNotExist();
  });

  test('the actions block renders inside the end group', async function (assert) {
    await render(hbs`
      <Woven::Topbar>
        <:actions><button type="button" data-test-action>Help</button></:actions>
      </Woven::Topbar>
    `);

    assert.dom(`${END} [data-test-action]`).hasText('Help');
  });

  test('without a user there is no divider in the end group', async function (assert) {
    await render(hbs`<Woven::Topbar />`);

    assert.dom(`${END} hr`).doesNotExist();
  });

  test('@userName renders a divider and the name', async function (assert) {
    await render(hbs`<Woven::Topbar @userName="Ada Lovelace" />`);

    assert.dom(`${END} hr.wu-divider`).hasAttribute('aria-orientation', 'vertical');
    assert.dom(`${END} span.flex.col .text-sm`).hasText('Ada Lovelace');
    assert.dom(`${END} .text-muted`).doesNotExist('no role line without @userRole');
  });

  test('@userRole renders a muted line under the name', async function (assert) {
    await render(hbs`<Woven::Topbar @userName="Ada" @userRole="Owner" />`);

    assert.dom(`${END} .text-sm.text-muted`).hasText('Owner');
    assert.dom(`${END} span.flex.col > span`).exists({ count: 2 });
  });

  test('@userRole alone renders nothing', async function (assert) {
    await render(hbs`<Woven::Topbar @userRole="Owner" />`);

    assert.dom(TOPBAR).doesNotIncludeText('Owner');
    assert.dom(`${END} hr`).doesNotExist();
  });

  test('the user block wins over @userName and gets the divider', async function (assert) {
    await render(hbs`
      <Woven::Topbar @userName="Ignored">
        <:user><span data-test-avatar>AL</span></:user>
      </Woven::Topbar>
    `);

    assert.dom(`${END} hr.wu-divider`).exists({ count: 1 });
    assert.dom(`${END} div.flex.x-center.gap-2 [data-test-avatar]`).hasText('AL');
    assert.dom(TOPBAR).doesNotIncludeText('Ignored');
  });

  test('actions come before the user in the end group', async function (assert) {
    await render(hbs`
      <Woven::Topbar @userName="Ada">
        <:actions><button type="button" data-test-action>Help</button></:actions>
      </Woven::Topbar>
    `);

    const end = this.element.querySelector(END);
    const action = end.querySelector('[data-test-action]');
    const divider = end.querySelector('hr');
    assert.true(
      Boolean(action.compareDocumentPosition(divider) & Node.DOCUMENT_POSITION_FOLLOWING),
    );
  });

  test('...attributes land on the header', async function (assert) {
    await render(hbs`<Woven::Topbar class="extra" data-test-x />`);

    assert.dom(TOPBAR).hasClass('extra');
    assert.dom(TOPBAR).hasClass('wu-topbar');
    assert.dom(TOPBAR).hasAttribute('data-test-x');
  });
});
