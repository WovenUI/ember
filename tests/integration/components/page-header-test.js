import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-page-header]';
const TITLE = '[data-test-wu-page-header-title]';
const SUBTITLE = '[data-test-wu-page-header-subtitle]';

module('Integration | Component | woven/page-header', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a header with the kit class', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="Marina Tower" />`);

    assert.dom(`header${ROOT}`).hasAttribute('class', 'wu-page-header');
  });

  test('@title renders the page h1 inside the main column', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="Marina Tower" />`);

    assert.dom(`${ROOT} .wu-page-header-main > h1${TITLE}`).hasText('Marina Tower');
    assert.dom(TITLE).hasClass('wu-page-header-title');
    assert.dom(SUBTITLE).doesNotExist();
  });

  test('@subtitle renders the text line under the title', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="Marina Tower" @subtitle="42 units" />`);

    assert.dom(`p${SUBTITLE}`).hasClass('wu-page-header-text');
    assert.dom(SUBTITLE).hasText('42 units');
  });

  test('@subtitle alone renders the main column without a title', async function (assert) {
    await render(hbs`<Woven::PageHeader @subtitle="42 units" />`);

    assert.dom('.wu-page-header-main').exists();
    assert.dom(TITLE).doesNotExist();
    assert.dom(SUBTITLE).hasText('42 units');
  });

  test('no title, subtitle or meta renders no main column', async function (assert) {
    await render(hbs`<Woven::PageHeader />`);

    assert.dom(ROOT).exists();
    assert.dom('.wu-page-header-main').doesNotExist();
  });

  test('@bordered adds the kit divided modifier', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="A" @bordered={{true}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-page-header divided');

    await render(hbs`<Woven::PageHeader @title="A" @bordered={{false}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-page-header');
  });

  test('the breadcrumb block renders as a direct child before the main column', async function (assert) {
    await render(hbs`
      <Woven::PageHeader @title="A">
        <:breadcrumb><nav data-test-crumbs>Home</nav></:breadcrumb>
      </Woven::PageHeader>
    `);

    const root = document.querySelector(ROOT);
    assert.strictEqual(root.firstElementChild, document.querySelector('[data-test-crumbs]'));
    assert.dom('[data-test-crumbs]').hasText('Home');
  });

  test('the meta block renders beside the title', async function (assert) {
    await render(hbs`
      <Woven::PageHeader @title="Contacts">
        <:meta><span data-test-meta>38 contacts</span></:meta>
      </Woven::PageHeader>
    `);

    assert.dom('[data-test-wu-page-header-meta] [data-test-meta]').hasText('38 contacts');
    assert.dom('[data-test-wu-page-header-meta]').hasClass('text-muted');
    const row = document.querySelector(TITLE).parentElement;
    assert.true(row.contains(document.querySelector('[data-test-wu-page-header-meta]')), 'title and meta share a row');
  });

  test('the meta block alone renders the main column without a title', async function (assert) {
    await render(hbs`
      <Woven::PageHeader><:meta><span>Draft</span></:meta></Woven::PageHeader>
    `);

    assert.dom('.wu-page-header-main [data-test-wu-page-header-meta]').hasText('Draft');
    assert.dom(TITLE).doesNotExist();
  });

  test('the actions block renders in the kit actions element', async function (assert) {
    await render(hbs`
      <Woven::PageHeader @title="A">
        <:actions><button type="button" data-test-act>Export</button></:actions>
      </Woven::PageHeader>
    `);

    assert.dom('[data-test-wu-page-header-actions]').hasClass('wu-page-header-actions');
    assert.dom('[data-test-wu-page-header-actions] [data-test-act]').hasText('Export');
    assert.strictEqual(
      document.querySelector(ROOT).lastElementChild,
      document.querySelector('[data-test-wu-page-header-actions]'),
      'actions come last',
    );
  });

  test('no actions block renders no actions element', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="A" />`);

    assert.dom('[data-test-wu-page-header-actions]').doesNotExist();
    assert.dom('[data-test-wu-page-header-meta]').doesNotExist();
  });

  test('...attributes land on the header', async function (assert) {
    await render(hbs`<Woven::PageHeader @title="A" class="custom" data-test-x="1" />`);

    assert.dom(ROOT).hasClass('wu-page-header').hasClass('custom').hasAttribute('data-test-x', '1');
  });
});
