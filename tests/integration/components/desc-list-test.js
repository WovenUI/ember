import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const LIST = '[data-test-wu-desc-list]';
const GROUP = '[data-test-wu-desc-list-group]';

module('Integration | Component | woven/desc-list', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a native dl with the kit class', async function (assert) {
    await render(hbs`<Woven::DescList />`);

    assert.strictEqual(document.querySelector(LIST).tagName, 'DL');
    assert.dom(LIST).hasAttribute('class', 'wu-desc-list');
  });

  test('@items render one div with a dt and a dd per entry, in order', async function (assert) {
    this.items = [
      { term: 'Tenant', description: 'Ahmed Khalid' },
      { term: 'Rent', description: 'AED 8,500' },
    ];
    await render(hbs`<Woven::DescList @items={{this.items}} />`);

    assert.dom(`${LIST} > div${GROUP}`).exists({ count: 2 });
    const groups = document.querySelectorAll(GROUP);
    assert.dom(groups[0].querySelector('dt[data-test-wu-desc-list-term]')).hasText('Tenant');
    assert.dom(groups[0].querySelector('dd[data-test-wu-desc-list-description]')).hasText('Ahmed Khalid');
    assert.dom(groups[1].querySelector('dt')).hasText('Rent');
    assert.dom(groups[1].querySelector('dd')).hasText('AED 8,500');
  });

  test('@items that is not an array renders no groups', async function (assert) {
    for (const items of [undefined, null, 'x', { term: 'a' }]) {
      this.set('items', items);
      await render(hbs`<Woven::DescList @items={{this.items}} />`);
      assert.dom(GROUP).doesNotExist(`${JSON.stringify(items)} renders nothing`);
    }
  });

  test('@horizontal adds the kit horizontal modifier both ways', async function (assert) {
    this.set('horizontal', true);
    await render(hbs`<Woven::DescList @horizontal={{this.horizontal}} />`);
    assert.dom(LIST).hasAttribute('class', 'wu-desc-list horizontal');

    this.set('horizontal', false);
    assert.dom(LIST).hasAttribute('class', 'wu-desc-list');
  });

  test('a default block replaces @items rendering', async function (assert) {
    this.items = [{ term: 'Ignored', description: 'Ignored' }];
    await render(hbs`
      <Woven::DescList @items={{this.items}}>
        <div data-test-custom><dt>Status</dt><dd>Active</dd></div>
      </Woven::DescList>
    `);

    assert.dom(GROUP).doesNotExist();
    assert.dom(`${LIST} [data-test-custom] dt`).hasText('Status');
    assert.dom(`${LIST} [data-test-custom] dd`).hasText('Active');
  });

  test('info rows render inside the list block', async function (assert) {
    await render(hbs`
      <Woven::DescList>
        <Woven::InfoRow @label="Tenant" @value="Ahmed Khalid" />
        <Woven::InfoRow @label="Lease ends">
          <span data-test-row-block>42 days left</span>
        </Woven::InfoRow>
      </Woven::DescList>
    `);

    const rows = document.querySelectorAll(`${LIST} [data-test-wu-info-row]`);
    assert.strictEqual(rows.length, 2, 'both rows are inside the list');
    assert.dom(rows[0]).hasClass('wu-info-row');
    assert.dom(rows[0].querySelector('[data-test-wu-info-row-label]')).hasText('Tenant');
    assert.dom(rows[0].querySelector('[data-test-wu-info-row-label]')).hasClass('wu-info-row-label');
    assert.dom(rows[0].querySelector('[data-test-wu-info-row-value]')).hasText('Ahmed Khalid');
    assert.dom(rows[0].querySelector('[data-test-wu-info-row-value]')).hasClass('wu-info-row-value');
    assert.dom(rows[1].querySelector('[data-test-wu-info-row-label]')).hasText('Lease ends');
    assert.dom(rows[1].querySelector('[data-test-wu-info-row-value] [data-test-row-block]')).hasText('42 days left');
  });

  test('an info row block replaces @value', async function (assert) {
    await render(hbs`
      <Woven::InfoRow @label="Rent" @value="Ignored">
        <b data-test-row-block>AED 8,500</b>
      </Woven::InfoRow>
    `);

    assert.dom('[data-test-wu-info-row-value]').hasText('AED 8,500');
    assert.dom('[data-test-wu-info-row-value] [data-test-row-block]').exists();
  });

  test('info row attributes land on its root', async function (assert) {
    await render(hbs`<Woven::InfoRow @label="Total" @value="AED 129,600" class="total" data-test-x />`);

    assert.dom('[data-test-wu-info-row]').hasClass('wu-info-row');
    assert.dom('[data-test-wu-info-row]').hasClass('total');
    assert.dom('[data-test-wu-info-row]').hasAttribute('data-test-x');
  });

  test('attributes land on the dl, kit layout classes included', async function (assert) {
    await render(hbs`<Woven::DescList @horizontal={{true}} class="bordered" data-test-x />`);

    assert.dom(LIST).hasClass('wu-desc-list');
    assert.dom(LIST).hasClass('horizontal');
    assert.dom(LIST).hasClass('bordered');
    assert.dom(LIST).hasAttribute('data-test-x');
  });
});
