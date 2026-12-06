import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, triggerKeyEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-tabs]';
const LIST = '[role="tablist"]';
const PANEL = '[role="tabpanel"]';
const trigger = (id) => `[data-test-wu-tabs-trigger="${id}"]`;

function threeTabs() {
  return [
    { id: 'all', label: 'All' },
    { id: 'open', label: 'Open' },
    { id: 'closed', label: 'Closed' },
  ];
}

module('Integration | Component | woven/tabs', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.tabs = threeTabs();
  });

  test('renders the kit tabs root, list and one tab per item', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-tabs');
    assert.dom(LIST).hasClass('wu-tabs-list');
    assert.dom('[role="tab"]').exists({ count: 3 });
    assert.dom(trigger('all')).hasClass('wu-tabs-tab');
    assert.dom(trigger('all')).hasAttribute('type', 'button');
    assert.dom(`${trigger('open')} span`).hasText('Open');
  });

  test('no @tabs renders an empty list', async function (assert) {
    await render(hbs`<Woven::Tabs />`);

    assert.dom(LIST).exists();
    assert.dom('[role="tab"]').doesNotExist();
  });

  test('@variant enclosed renders card and pills renders boxed', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @variant="enclosed" />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-tabs card');

    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @variant="pills" />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-tabs boxed');
  });

  test('an unknown @variant renders the default tabs', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @variant="line" />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-tabs');
  });

  test('@vertical adds vertical and flips aria-orientation', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);
    assert.dom(LIST).hasAttribute('aria-orientation', 'horizontal');
    assert.dom(ROOT).doesNotHaveClass('vertical');

    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @vertical={{true}} @variant="enclosed" />`);
    assert.dom(LIST).hasAttribute('aria-orientation', 'vertical');
    assert.dom(ROOT).hasAttribute('class', 'wu-tabs card vertical');
  });

  test('uncontrolled, the first tab starts selected and tabbable', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('all')).hasAttribute('tabindex', '0');
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'false');
    assert.dom(trigger('open')).hasAttribute('tabindex', '-1');
  });

  test('uncontrolled, a disabled first tab is skipped for the start', async function (assert) {
    this.tabs[0].disabled = true;
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    assert.dom(trigger('all')).isDisabled();
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'false');
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('open')).isNotDisabled();
  });

  test('clicking a tab selects it and calls @onChange with the id and tab', async function (assert) {
    const calls = [];
    this.onChange = (id, tab) => calls.push([id, tab.label]);
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @onChange={{this.onChange}} />`);

    await click(trigger('closed'));

    assert.deepEqual(calls, [['closed', 'Closed']]);
    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('closed')).hasAttribute('tabindex', '0');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'false');
  });

  test('clicking works without @onChange', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    await click(trigger('open'));

    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');
  });

  test('controlled by @activeTab, a click reports but does not move the selection', async function (assert) {
    const calls = [];
    this.onChange = (id) => calls.push(id);
    await render(
      hbs`<Woven::Tabs @tabs={{this.tabs}} @activeTab="open" @onChange={{this.onChange}} />`,
    );
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');

    await click(trigger('closed'));

    assert.deepEqual(calls, ['closed']);
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'false');
  });

  test('changing @activeTab moves the selection', async function (assert) {
    this.set('active', 'all');
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @activeTab={{this.active}} />`);
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');

    this.set('active', 'closed');

    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'false');
  });

  test('ArrowRight and ArrowLeft move and wrap, and focus follows', async function (assert) {
    const calls = [];
    this.onChange = (id) => calls.push(id);
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('open')).isFocused();

    await triggerKeyEvent(LIST, 'keydown', 'ArrowLeft');
    await triggerKeyEvent(LIST, 'keydown', 'ArrowLeft');
    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'true', 'wraps to the end');
    assert.dom(trigger('closed')).isFocused();

    await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true', 'wraps to the start');
    assert.deepEqual(calls, ['open', 'all', 'closed', 'all']);
  });

  test('Home and End jump to the first and last enabled tab', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    await triggerKeyEvent(LIST, 'keydown', 'End');
    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'true');

    await triggerKeyEvent(LIST, 'keydown', 'Home');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');
  });

  test('the arrow keys skip disabled tabs', async function (assert) {
    this.tabs[1].disabled = true;
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');

    assert.dom(trigger('closed')).hasAttribute('aria-selected', 'true');
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'false');
  });

  test('other keys do nothing', async function (assert) {
    const calls = [];
    this.onChange = (id) => calls.push(id);
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(LIST, 'keydown', 'ArrowDown');
    await triggerKeyEvent(LIST, 'keydown', 'Enter');

    assert.deepEqual(calls, []);
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');
  });

  test('@vertical uses ArrowDown and ArrowUp, not the horizontal arrows', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @vertical={{true}} />`);

    await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true', 'ArrowRight is ignored');

    await triggerKeyEvent(LIST, 'keydown', 'ArrowDown');
    assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');

    await triggerKeyEvent(LIST, 'keydown', 'ArrowUp');
    assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');
  });

  test('in a right to left document ArrowLeft moves forward', async function (assert) {
    const previous = document.documentElement.dir;
    document.documentElement.dir = 'rtl';
    try {
      await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

      await triggerKeyEvent(LIST, 'keydown', 'ArrowLeft');
      assert.dom(trigger('open')).hasAttribute('aria-selected', 'true');

      await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');
      assert.dom(trigger('all')).hasAttribute('aria-selected', 'true');
    } finally {
      document.documentElement.dir = previous;
    }
  });

  test('a tab with count renders a badge, including zero', async function (assert) {
    this.tabs = [
      { id: 'all', label: 'All', count: 1200 },
      { id: 'none', label: 'None', count: 0 },
      { id: 'plain', label: 'Plain' },
    ];
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @locale="en-US" />`);

    assert.dom('[data-test-wu-tabs-count="all"]').hasClass('wu-badge');
    assert.dom('[data-test-wu-tabs-count="all"]').hasText('1,200');
    assert.dom('[data-test-wu-tabs-count="none"]').hasText('0');
    assert.dom('[data-test-wu-tabs-count="plain"]').doesNotExist();
  });

  test('@locale groups the count for that locale', async function (assert) {
    this.tabs = [{ id: 'all', label: 'All', count: 1200 }];
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} @locale="de-DE" />`);

    assert.dom('[data-test-wu-tabs-count="all"]').hasText('1.200');
  });

  test('a tab icon renders a hidden Woven::Icon', async function (assert) {
    this.tabs = [{ id: 'all', label: 'All', icon: 'house' }, { id: 'x', label: 'X' }];
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    assert.dom(`${trigger('all')} i.ph.ph-house`).hasAttribute('aria-hidden', 'true');
    assert.dom(`${trigger('x')} i`).doesNotExist();
  });

  test('the icon block replaces the tab icon and receives the tab', async function (assert) {
    this.tabs = [{ id: 'all', label: 'All', icon: 'house' }, { id: 'x', label: 'X' }];
    await render(hbs`
      <Woven::Tabs @tabs={{this.tabs}}>
        <:icon as |tab|><b data-test-own-icon={{tab.id}}>*</b></:icon>
      </Woven::Tabs>
    `);

    assert.dom(`${trigger('all')} [data-test-own-icon="all"]`).exists();
    assert.dom(`${trigger('x')} [data-test-own-icon="x"]`).exists();
    assert.dom(`${trigger('all')} i`).doesNotExist();
    assert.dom(PANEL).doesNotExist('a named block alone renders no panel');
  });

  test('without a default block there is no panel and no aria-controls', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} />`);

    assert.dom(PANEL).doesNotExist();
    assert.dom(trigger('all')).doesNotHaveAttribute('aria-controls');
  });

  test('the default block renders the panel, yields the current tab and wires the ids', async function (assert) {
    await render(hbs`
      <Woven::Tabs @tabs={{this.tabs}} as |current|>
        <p data-test-current>{{current}}</p>
      </Woven::Tabs>
    `);

    const panel = this.element.querySelector(PANEL);
    const tab = this.element.querySelector(trigger('all'));
    assert.dom(panel).hasClass('wu-tabs-panel');
    assert.dom(panel).hasAttribute('tabindex', '0');
    assert.dom(panel).hasAttribute('data-test-wu-tabs-panel', 'all');
    assert.dom(panel).hasAttribute('aria-labelledby', tab.id);
    assert.dom(tab).hasAttribute('aria-controls', panel.id);
    assert.dom('[data-test-current]').hasText('all');

    await click(trigger('closed'));

    assert.dom('[data-test-current]').hasText('closed');
    assert.dom(PANEL).hasAttribute('data-test-wu-tabs-panel', 'closed');
    assert
      .dom(PANEL)
      .hasAttribute('aria-labelledby', this.element.querySelector(trigger('closed')).id);
  });

  test('two tab sets get distinct ids', async function (assert) {
    await render(hbs`
      <Woven::Tabs @tabs={{this.tabs}} data-test-set="a" as |c|>{{c}}</Woven::Tabs>
      <Woven::Tabs @tabs={{this.tabs}} data-test-set="b" as |c|>{{c}}</Woven::Tabs>
    `);

    const a = this.element.querySelector(`[data-test-set="a"] ${PANEL}`).id;
    const b = this.element.querySelector(`[data-test-set="b"] ${PANEL}`).id;
    assert.notStrictEqual(a, b);
  });

  test('...attributes land on the root', async function (assert) {
    await render(hbs`<Woven::Tabs @tabs={{this.tabs}} class="extra" data-test-x />`);

    assert.dom(ROOT).hasClass('extra');
    assert.dom(ROOT).hasClass('wu-tabs');
    assert.dom(ROOT).hasAttribute('data-test-x');
  });

  test('arrow keys do nothing when every tab is disabled', async function (assert) {
    const changes = [];
    this.tabs = [
      { id: 'a', label: 'A', disabled: true },
      { id: 'b', label: 'B', disabled: true },
    ];
    this.onChange = (id) => changes.push(id);
    await render(
      hbs`<Woven::Tabs @tabs={{this.tabs}} @onChange={{this.onChange}} />`,
    );

    await triggerKeyEvent(LIST, 'keydown', 'ArrowRight');
    await triggerKeyEvent(LIST, 'keydown', 'End');

    assert.deepEqual(changes, []);
    assert.dom('[role="tab"][aria-selected="true"]').doesNotExist();
  });
});
