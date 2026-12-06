import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const CARD = '[data-test-wu-card]';
const HEADER = '[data-test-wu-card-header]';
const BODY = '[data-test-wu-card-body]';
const FOOTER = '[data-test-wu-card-footer]';

module('Integration | Component | woven/card', function (hooks) {
  setupRenderingTest(hooks);

  test('an empty card renders only the root', async function (assert) {
    await render(hbs`<Woven::Card />`);

    assert.dom(CARD).hasAttribute('class', 'wu-card');
    assert.dom(HEADER).doesNotExist();
    assert.dom(BODY).doesNotExist();
    assert.dom(FOOTER).doesNotExist();
  });

  test('@title renders an h3 kit title in the header', async function (assert) {
    await render(hbs`<Woven::Card @title="Marina Tower" />`);

    assert.dom(HEADER).hasClass('wu-card-header');
    assert.dom(`${HEADER} h3[data-test-wu-card-title]`).hasText('Marina Tower');
    assert.dom('[data-test-wu-card-title]').hasClass('wu-card-title');
    assert.dom('[data-test-wu-card-subtitle]').doesNotExist();
  });

  test('the title keeps the CSS kit weight, not a forced bold', async function (assert) {
    await render(hbs`<Woven::Card @title="Marina Tower" />`);

    assert.strictEqual(
      getComputedStyle(document.querySelector('[data-test-wu-card-title]')).fontWeight,
      '600',
      'the kit wu-card-title weight (semibold) wins',
    );
  });

  test('@subtitle renders a muted line under the title', async function (assert) {
    await render(hbs`<Woven::Card @title="Marina Tower" @subtitle="Unit 204" />`);

    assert.dom('[data-test-wu-card-subtitle]').hasText('Unit 204');
    assert.dom('[data-test-wu-card-subtitle]').hasClass('text-sm');
    assert.dom('[data-test-wu-card-subtitle]').hasClass('text-muted');
  });

  test('@subtitle alone still renders the header, without a title', async function (assert) {
    await render(hbs`<Woven::Card @subtitle="Unit 204" />`);

    assert.dom(HEADER).exists();
    assert.dom('[data-test-wu-card-title]').doesNotExist();
    assert.dom('[data-test-wu-card-subtitle]').hasText('Unit 204');
  });

  test('the header block replaces the title and subtitle header', async function (assert) {
    await render(hbs`
      <Woven::Card @title="Ignored" @subtitle="Ignored too">
        <:header><span data-test-custom-header>Custom</span></:header>
      </Woven::Card>
    `);

    assert.dom(HEADER).exists({ count: 1 });
    assert.dom(`${HEADER} [data-test-custom-header]`).hasText('Custom');
    assert.dom('[data-test-wu-card-title]').doesNotExist();
    assert.dom('[data-test-wu-card-subtitle]').doesNotExist();
  });

  test('the default block renders into the kit body', async function (assert) {
    await render(hbs`<Woven::Card><p data-test-content>Sea-facing</p></Woven::Card>`);

    assert.dom(BODY).hasClass('wu-card-body');
    assert.dom(`${BODY} [data-test-content]`).hasText('Sea-facing');
  });

  test('the body block renders into the kit body', async function (assert) {
    await render(hbs`
      <Woven::Card>
        <:body><p data-test-named-body>Named</p></:body>
      </Woven::Card>
    `);

    assert.dom(BODY).exists({ count: 1 });
    assert.dom(`${BODY} [data-test-named-body]`).hasText('Named');
  });

  test('the body block wins over the default block', async function (assert) {
    await render(hbs`
      <Woven::Card>
        <:default><p data-test-default>Default</p></:default>
        <:body><p data-test-named-body>Named</p></:body>
      </Woven::Card>
    `);

    assert.dom(BODY).exists({ count: 1 });
    assert.dom('[data-test-named-body]').exists();
    assert.dom('[data-test-default]').doesNotExist();
  });

  test('the footer block renders the kit footer', async function (assert) {
    await render(hbs`
      <Woven::Card @title="Occupancy">
        <:footer><button type="button" data-test-action>View</button></:footer>
      </Woven::Card>
    `);

    assert.dom(FOOTER).hasClass('wu-card-footer');
    assert.dom(`${FOOTER} [data-test-action]`).hasText('View');
    assert.dom(BODY).doesNotExist('a footer alone adds no body');
  });

  test('header, body and footer render in that order', async function (assert) {
    await render(hbs`
      <Woven::Card @title="T">
        <:body>B</:body>
        <:footer>F</:footer>
      </Woven::Card>
    `);

    const children = [...document.querySelector(CARD).children].map((el) => el.className);
    assert.deepEqual(children, ['wu-card-header', 'wu-card-body', 'wu-card-footer']);
  });

  test('attributes land on the root', async function (assert) {
    await render(hbs`<Woven::Card class="extra" data-test-x />`);

    assert.dom(CARD).hasClass('wu-card');
    assert.dom(CARD).hasClass('extra');
    assert.dom(CARD).hasAttribute('data-test-x');
  });
});
