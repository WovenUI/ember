import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const LIST = '[data-test-wu-list]';
const ITEM = '[data-test-wu-list-item]';

module('Integration | Component | woven/list', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders an unordered kit list with the list role', async function (assert) {
    await render(hbs`<Woven::List @items={{array "One"}} />`);

    assert.dom(`ul${LIST}`).exists();
    assert.dom(LIST).hasAttribute('class', 'wu-list');
    assert.dom(LIST).hasAttribute('role', 'list');
  });

  test('@ordered renders an ol with the same class and role', async function (assert) {
    await render(hbs`<Woven::List @ordered={{true}} @items={{array "One"}} />`);

    assert.dom(`ol${LIST}`).exists();
    assert.dom(`ul${LIST}`).doesNotExist();
    assert.dom(LIST).hasAttribute('class', 'wu-list');
    assert.dom(LIST).hasAttribute('role', 'list');
  });

  test('@compact adds the kit sm modifier in both elements', async function (assert) {
    await render(hbs`<Woven::List @compact={{true}} @items={{array "One"}} />`);
    assert.dom(`ul${LIST}`).hasAttribute('class', 'wu-list sm');

    await render(hbs`<Woven::List @ordered={{true}} @compact={{true}} @items={{array "One"}} />`);
    assert.dom(`ol${LIST}`).hasAttribute('class', 'wu-list sm');
  });

  test('string items render as titled rows without an icon', async function (assert) {
    await render(hbs`<Woven::List @items={{array "Alpha" "Beta"}} />`);

    assert.dom(`li${ITEM}`).exists({ count: 2 });
    assert.dom(ITEM).hasClass('wu-list-item');
    const titles = [...document.querySelectorAll(`${ITEM} .wu-list-body .wu-list-title`)];
    assert.deepEqual(titles.map((el) => el.textContent.trim()), ['Alpha', 'Beta']);
    assert.dom(`${ITEM} [aria-hidden="true"]`).doesNotExist();
  });

  test('object items render their label and a hidden icon', async function (assert) {
    this.items = [{ label: 'Rent', icon: '★' }, { label: 'Fees' }];
    await render(hbs`<Woven::List @items={{this.items}} />`);

    const rows = document.querySelectorAll(ITEM);
    assert.dom(rows[0].querySelector('[aria-hidden="true"]')).hasText('★');
    assert.dom(rows[0].querySelector('.wu-list-title')).hasText('Rent');
    assert.dom(rows[1].querySelector('[aria-hidden="true"]')).doesNotExist();
    assert.dom(rows[1].querySelector('.wu-list-title')).hasText('Fees');
  });

  test('ordered lists render items the same way', async function (assert) {
    this.items = ['One', { label: 'Two', icon: '2' }];
    await render(hbs`<Woven::List @ordered={{true}} @items={{this.items}} />`);

    assert.dom(`ol${LIST} > li${ITEM}`).exists({ count: 2 });
    assert.dom(`${ITEM}:nth-child(2) [aria-hidden="true"]`).hasText('2');
  });

  test('a non-array @items renders an empty list', async function (assert) {
    await render(hbs`<Woven::List @items="nope" />`);
    assert.dom(LIST).exists();
    assert.dom(ITEM).doesNotExist();

    await render(hbs`<Woven::List />`);
    assert.dom(ITEM).doesNotExist();
  });

  test('a default block wins over @items', async function (assert) {
    await render(hbs`
      <Woven::List @items={{array "Ignored"}}><li data-test-own>Own</li></Woven::List>
    `);

    assert.dom(`${LIST} > [data-test-own]`).hasText('Own');
    assert.dom(ITEM).doesNotExist();
    assert.dom(LIST).doesNotIncludeText('Ignored');
  });

  test('an ordered list yields its block too', async function (assert) {
    await render(hbs`
      <Woven::List @ordered={{true}}><li data-test-own>Own</li></Woven::List>
    `);

    assert.dom(`ol${LIST} > [data-test-own]`).exists();
  });

  test('plain, inline and bordered add no class', async function (assert) {
    await render(hbs`
      <Woven::List @plain={{true}} @inline={{true}} @bordered={{true}} @items={{array "One"}} />
    `);

    assert.dom(LIST).hasAttribute('class', 'wu-list');
  });

  test('...attributes land on the list in both elements', async function (assert) {
    await render(hbs`<Woven::List class="custom" data-test-x="1" @items={{array "One"}} />`);
    assert.dom(`ul${LIST}`).hasClass('custom').hasClass('wu-list').hasAttribute('data-test-x', '1');

    await render(hbs`<Woven::List @ordered={{true}} class="custom" data-test-x="2" @items={{array "One"}} />`);
    assert.dom(`ol${LIST}`).hasClass('custom').hasAttribute('data-test-x', '2');
  });
});

module('Integration | Component | woven/list-item', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the kit item with main and actions blocks', async function (assert) {
    await render(hbs`
      <Woven::ListItem>
        <:main><span data-test-main>Unit 1204</span></:main>
        <:actions><button type="button" data-test-act>Edit</button></:actions>
      </Woven::ListItem>
    `);

    assert.dom(`div${ITEM}`).hasAttribute('class', 'wu-list-item flex');
    assert.dom('[data-test-wu-list-item-main] [data-test-main]').hasText('Unit 1204');
    assert.dom('[data-test-wu-list-item-main]').hasClass('grow');
    assert.dom('[data-test-wu-list-item-actions] [data-test-act]').hasText('Edit');
  });

  test('main grows so the actions trail at the end of the row', async function (assert) {
    await render(hbs`
      <div style="inline-size: 400px">
        <Woven::ListItem>
          <:main>Unit</:main>
          <:actions><button type="button">Edit</button></:actions>
        </Woven::ListItem>
      </div>
    `);

    const item = document.querySelector('[data-test-wu-list-item]');
    const main = document.querySelector('[data-test-wu-list-item-main]');
    const actions = document.querySelector('[data-test-wu-list-item-actions]');
    assert.dom(item).hasClass('flex');
    assert.strictEqual(getComputedStyle(main).flexGrow, '1', 'main grows');
    assert.ok(
      Math.abs(item.getBoundingClientRect().right - actions.getBoundingClientRect().right) < 1,
      'the actions end at the row end',
    );
  });

  test('main comes before actions', async function (assert) {
    await render(hbs`
      <Woven::ListItem><:main>M</:main><:actions>A</:actions></Woven::ListItem>
    `);

    const [first, second] = document.querySelector(ITEM).children;
    assert.true(first.hasAttribute('data-test-wu-list-item-main'));
    assert.true(second.hasAttribute('data-test-wu-list-item-actions'));
  });

  test('only the main block renders no actions wrapper', async function (assert) {
    await render(hbs`<Woven::ListItem><:main>M</:main></Woven::ListItem>`);

    assert.dom('[data-test-wu-list-item-main]').exists();
    assert.dom('[data-test-wu-list-item-actions]').doesNotExist();
  });

  test('only the actions block renders no main wrapper', async function (assert) {
    await render(hbs`<Woven::ListItem><:actions>A</:actions></Woven::ListItem>`);

    assert.dom('[data-test-wu-list-item-main]').doesNotExist();
    assert.dom('[data-test-wu-list-item-actions]').hasText('A');
  });

  test('no blocks render an empty item', async function (assert) {
    await render(hbs`<Woven::ListItem />`);

    assert.dom(ITEM).exists();
    assert.strictEqual(document.querySelector(ITEM).childElementCount, 0);
  });

  test('...attributes land on the item', async function (assert) {
    await render(hbs`<Woven::ListItem class="custom" data-test-x="1"><:main>M</:main></Woven::ListItem>`);

    assert.dom(ITEM).hasClass('wu-list-item').hasClass('custom').hasAttribute('data-test-x', '1');
  });
});
