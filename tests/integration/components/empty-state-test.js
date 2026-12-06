import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-empty-state]';
const ICON = '[data-test-wu-empty-state-icon]';
const TITLE = '[data-test-wu-empty-state-title]';
const DESCRIPTION = '[data-test-wu-empty-state-description]';
const ACTIONS = '[data-test-wu-empty-state-actions]';

module('Integration | Component | woven/empty-state', function (hooks) {
  setupRenderingTest(hooks);

  test('an empty call renders only the kit root', async function (assert) {
    await render(hbs`<Woven::EmptyState />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-empty-state');
    assert.dom(ICON).doesNotExist();
    assert.dom(TITLE).doesNotExist();
    assert.dom(DESCRIPTION).doesNotExist();
    assert.dom(ACTIONS).doesNotExist();
  });

  test('@title and @description render their kit parts', async function (assert) {
    await render(hbs`<Woven::EmptyState @title="No leases" @description="Add the first lease." />`);

    assert.dom(TITLE).hasText('No leases');
    assert.dom(TITLE).hasClass('wu-empty-state-title');
    assert.dom(DESCRIPTION).hasText('Add the first lease.');
    assert.dom(DESCRIPTION).hasClass('wu-empty-state-text');
  });

  test('@icon renders a decorative icon slot', async function (assert) {
    await render(hbs`<Woven::EmptyState @icon="📄" />`);

    assert.dom(ICON).hasText('📄');
    assert.dom(ICON).hasClass('wu-empty-state-icon');
    assert.dom(ICON).hasAttribute('aria-hidden', 'true');
  });

  test('the icon block wins over @icon', async function (assert) {
    await render(hbs`
      <Woven::EmptyState @icon="ignored">
        <:icon><svg data-test-svg></svg></:icon>
      </Woven::EmptyState>
    `);

    assert.dom(ICON).exists({ count: 1 });
    assert.dom(`${ICON} [data-test-svg]`).exists();
    assert.dom(ICON).doesNotIncludeText('ignored');
    assert.dom(ICON).hasAttribute('aria-hidden', 'true');
  });

  test('the actions block renders in the kit actions row', async function (assert) {
    await render(hbs`
      <Woven::EmptyState @title="No leases">
        <:actions><button type="button" data-test-action>Add lease</button></:actions>
      </Woven::EmptyState>
    `);

    assert.dom(ACTIONS).hasClass('wu-empty-state-actions');
    assert.dom(`${ACTIONS} [data-test-action]`).hasText('Add lease');
  });

  test('sm and xs render the kit sm modifier', async function (assert) {
    for (const size of ['sm', 'xs']) {
      this.set('size', size);
      await render(hbs`<Woven::EmptyState @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-empty-state sm', `${size} renders sm`);
    }
  });

  test('md, lg, xl and unknown sizes render the default', async function (assert) {
    for (const size of ['md', 'lg', 'xl', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::EmptyState @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-empty-state', `${size} renders the default`);
    }
  });

  test('@bordered maps to the kit dashed modifier both ways', async function (assert) {
    this.set('bordered', true);
    await render(hbs`<Woven::EmptyState @size="sm" @bordered={{this.bordered}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-empty-state sm dashed');

    this.set('bordered', false);
    assert.dom(ROOT).hasAttribute('class', 'wu-empty-state sm');
  });

  test('parts render in icon, title, description, actions order', async function (assert) {
    await render(hbs`
      <Woven::EmptyState @icon="i" @title="T" @description="D">
        <:actions>A</:actions>
      </Woven::EmptyState>
    `);

    const classes = [...document.querySelector(ROOT).children].map((el) => el.className);
    assert.deepEqual(classes, [
      'wu-empty-state-icon',
      'wu-empty-state-title',
      'wu-empty-state-text',
      'wu-empty-state-actions',
    ]);
  });

  test('attributes land on the root', async function (assert) {
    await render(hbs`<Woven::EmptyState class="extra" data-test-x />`);

    assert.dom(ROOT).hasClass('wu-empty-state');
    assert.dom(ROOT).hasClass('extra');
    assert.dom(ROOT).hasAttribute('data-test-x');
  });
});
