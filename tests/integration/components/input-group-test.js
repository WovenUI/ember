import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-input-group]';

module('Integration | Component | woven/input-group', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the kit root and yields the control', async function (assert) {
    await render(hbs`
      <Woven::InputGroup><input class="wu-input" data-test-control /></Woven::InputGroup>
    `);

    assert.dom(ROOT).hasAttribute('class', 'wu-input-group');
    assert.dom(`${ROOT} > [data-test-control]`).exists('the control is a direct child');
  });

  test('@prepend renders an addon before the control', async function (assert) {
    await render(hbs`
      <Woven::InputGroup @prepend="AED"><input data-test-control /></Woven::InputGroup>
    `);

    assert.dom('[data-test-wu-input-group-prepend]').hasClass('wu-input-group-text');
    assert.dom('[data-test-wu-input-group-prepend]').hasText('AED');
    assert.strictEqual(
      document.querySelector(ROOT).firstElementChild,
      document.querySelector('[data-test-wu-input-group-prepend]'),
      'the prepend addon comes first',
    );
    assert.dom('[data-test-wu-input-group-append]').doesNotExist();
  });

  test('@append renders an addon after the control', async function (assert) {
    await render(hbs`
      <Woven::InputGroup @append="/ month"><input data-test-control /></Woven::InputGroup>
    `);

    assert.dom('[data-test-wu-input-group-append]').hasClass('wu-input-group-text');
    assert.dom('[data-test-wu-input-group-append]').hasText('/ month');
    assert.strictEqual(
      document.querySelector(ROOT).lastElementChild,
      document.querySelector('[data-test-wu-input-group-append]'),
      'the append addon comes last',
    );
    assert.dom('[data-test-wu-input-group-prepend]').doesNotExist();
  });

  test('both addons surround the control', async function (assert) {
    await render(hbs`
      <Woven::InputGroup @prepend="AED" @append=".00"><input data-test-control /></Woven::InputGroup>
    `);

    const children = [...document.querySelector(ROOT).children];
    assert.deepEqual(
      children.map((el) => el.hasAttribute('data-test-wu-input-group-prepend')
        ? 'prepend'
        : el.hasAttribute('data-test-wu-input-group-append')
          ? 'append'
          : 'control'),
      ['prepend', 'control', 'append'],
    );
  });

  test('empty addon values render no addon', async function (assert) {
    await render(hbs`
      <Woven::InputGroup @prepend="" @append={{null}}><input data-test-control /></Woven::InputGroup>
    `);

    assert.dom('.wu-input-group-text').doesNotExist();
  });

  test('@size adds no class, since the kit group has no sizes', async function (assert) {
    await render(hbs`
      <Woven::InputGroup @size="lg" @prepend="AED"><input data-test-control /></Woven::InputGroup>
    `);

    assert.dom(ROOT).hasAttribute('class', 'wu-input-group');
  });

  test('...attributes land on the root', async function (assert) {
    await render(hbs`
      <Woven::InputGroup class="custom" data-test-x="1"><input /></Woven::InputGroup>
    `);

    assert.dom(ROOT).hasClass('custom');
    assert.dom(ROOT).hasClass('wu-input-group');
    assert.dom(ROOT).hasAttribute('data-test-x', '1');
  });
});
