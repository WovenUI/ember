import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const STAT = '[data-test-wu-stat]';
const ICON = '[data-test-wu-stat-icon]';
const LABEL = '[data-test-wu-stat-label]';
const VALUE = '[data-test-wu-stat-value]';
const DELTA = '[data-test-wu-stat-delta]';
const CONTENT = '[data-test-wu-stat-content]';

module('Integration | Component | woven/stat', function (hooks) {
  setupRenderingTest(hooks);

  test('without @route or @href it renders a div with the kit stat class', async function (assert) {
    await render(hbs`<Woven::Stat @value="12" />`);

    assert.strictEqual(this.element.querySelector(STAT).tagName, 'DIV');
    assert.dom(STAT).hasAttribute('class', 'wu-stat');
  });

  test('sizes fold into sm and lg', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Stat @size={{this.size}} @value="1" />`);
      assert.dom(STAT).hasAttribute('class', `wu-stat ${modifier}`, `${size} renders ${modifier}`);
    }
  });

  test('md and unknown sizes render the default stat', async function (assert) {
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Stat @size={{this.size}} @value="1" />`);
      assert.dom(STAT).hasAttribute('class', 'wu-stat', `${size} renders the default`);
    }
  });

  test('@href renders an anchor with the same body', async function (assert) {
    await render(hbs`<Woven::Stat @href="/reports" @label="Rent" @value="9" />`);

    assert.dom(`a${STAT}`).hasAttribute('href', '/reports');
    assert.dom(`a${STAT}`).hasClass('wu-stat');
    assert.dom(`a${STAT} ${LABEL}`).hasText('Rent');
    assert.dom(`a${STAT} ${VALUE}`).hasText('9');
  });

  test('@route with @model renders a link to that route', async function (assert) {
    this.owner.setupRouter();
    await render(hbs`<Woven::Stat @route="leases.detail" @model="7" @value="3" />`);

    assert.dom(`a${STAT}`).hasAttribute('href', '/leases/7');
    assert.dom(`a${STAT}`).hasClass('wu-stat');
    assert.dom(`a${STAT} ${VALUE}`).hasText('3');
  });

  test('@route with @models fills several segments and wins over @model', async function (assert) {
    this.owner.setupRouter();
    await render(
      hbs`<Woven::Stat @route="properties.unit" @models={{array "a3" "u4"}} @model="ignored" @value="1" />`,
    );

    assert.dom(`a${STAT}`).hasAttribute('href', '/properties/a3/unit/u4');
  });

  test('@route with @query adds query params', async function (assert) {
    this.owner.setupRouter();
    await render(
      hbs`<Woven::Stat @route="leases.detail" @model="7" @query={{hash tab="rent"}} @value="1" />`,
    );

    assert.dom(`a${STAT}`).hasAttribute('href', '/leases/7?tab=rent');
  });

  test('@route wins over @href', async function (assert) {
    this.owner.setupRouter();
    await render(hbs`<Woven::Stat @route="leases.detail" @model="7" @href="/other" @value="1" />`);

    assert.dom(`a${STAT}`).hasAttribute('href', '/leases/7');
  });

  test('...attributes land on the root in every mode', async function (assert) {
    this.owner.setupRouter();
    await render(hbs`
      <Woven::Stat @value="1" class="extra" data-test-x="div" />
      <Woven::Stat @href="/r" @value="1" class="extra" data-test-x="a" />
      <Woven::Stat @route="leases.detail" @model="7" @value="1" class="extra" data-test-x="link" />
    `);

    for (const mode of ['div', 'a', 'link']) {
      assert.dom(`${STAT}[data-test-x="${mode}"]`).hasClass('extra', `${mode} takes the class`);
      assert.dom(`${STAT}[data-test-x="${mode}"]`).hasClass('wu-stat');
    }
  });
});

module('Integration | Component | woven/stat-inner', function (hooks) {
  setupRenderingTest(hooks);

  test('@value always renders in the kit value part', async function (assert) {
    await render(hbs`<Woven::Stat @value="1,200" />`);

    assert.dom(VALUE).hasClass('wu-stat-value');
    assert.dom(VALUE).hasText('1,200');
  });

  test('the value part renders even without @value', async function (assert) {
    await render(hbs`<Woven::Stat />`);

    assert.dom(VALUE).exists();
    assert.dom(VALUE).hasText('');
  });

  test('@label renders the kit label part, and is absent without it', async function (assert) {
    await render(hbs`<Woven::Stat @label="Collected" @value="1" />`);
    assert.dom(LABEL).hasClass('wu-stat-label');
    assert.dom(LABEL).hasText('Collected');

    await render(hbs`<Woven::Stat @value="1" />`);
    assert.dom(LABEL).doesNotExist();
  });

  test('@delta renders the kit delta part, and is absent without it', async function (assert) {
    await render(hbs`<Woven::Stat @delta="+4%" @value="1" />`);
    assert.dom(DELTA).hasAttribute('class', 'wu-stat-delta');
    assert.dom(DELTA).hasText('+4%');

    await render(hbs`<Woven::Stat @value="1" />`);
    assert.dom(DELTA).doesNotExist();
  });

  test('@variant success and danger color the delta', async function (assert) {
    for (const variant of ['success', 'danger']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Stat @variant={{this.variant}} @delta="+1" @value="1" />`);
      assert.dom(DELTA).hasAttribute('class', `wu-stat-delta ${variant}`, `${variant} reaches the delta`);
      assert.dom(STAT).hasAttribute('class', 'wu-stat', `${variant} stays off the root`);
    }
  });

  test('other and unknown variants leave the delta plain', async function (assert) {
    for (const variant of ['brand', 'warning', 'info', 'nope']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Stat @variant={{this.variant}} @delta="+1" @value="1" />`);
      assert.dom(DELTA).hasAttribute('class', 'wu-stat-delta', `${variant} renders the default delta`);
    }
  });

  test('@icon renders a hidden icon span', async function (assert) {
    await render(hbs`<Woven::Stat @icon="$" @value="1" />`);

    assert.dom(ICON).hasText('$');
    assert.dom(ICON).hasAttribute('aria-hidden', 'true');
  });

  test('no icon span without @icon or an icon block', async function (assert) {
    await render(hbs`<Woven::Stat @value="1" />`);

    assert.dom(ICON).doesNotExist();
  });

  test('the icon block wins over @icon', async function (assert) {
    await render(hbs`
      <Woven::Stat @icon="$" @value="1">
        <:icon><b data-test-own-icon>i</b></:icon>
      </Woven::Stat>
    `);

    assert.dom(ICON).exists({ count: 1 });
    assert.dom(ICON).hasAttribute('aria-hidden', 'true');
    assert.dom(`${ICON} [data-test-own-icon]`).exists();
    assert.dom(ICON).doesNotIncludeText('$');
  });

  test('the content block renders in its own wrapper, absent without it', async function (assert) {
    await render(hbs`
      <Woven::Stat @value="1">
        <:content><span data-test-spark>spark</span></:content>
      </Woven::Stat>
    `);
    assert.dom(`${CONTENT} [data-test-spark]`).hasText('spark');

    await render(hbs`<Woven::Stat @value="1" />`);
    assert.dom(CONTENT).doesNotExist();
  });

  test('parts render in order: icon, label, value, delta, content', async function (assert) {
    await render(hbs`
      <Woven::Stat @icon="$" @label="L" @value="V" @delta="D">
        <:content>C</:content>
      </Woven::Stat>
    `);

    const order = Array.from(this.element.querySelector(STAT).children).map(
      (child) => child.textContent.trim(),
    );
    assert.deepEqual(order, ['$', 'L', 'V', 'D', 'C']);
  });

  test('the anchor and link modes share the same parts', async function (assert) {
    this.owner.setupRouter();
    await render(hbs`
      <Woven::Stat @href="/r" @icon="$" @label="L" @value="V" @delta="D" @variant="success" data-test-mode="a">
        <:content>C</:content>
      </Woven::Stat>
      <Woven::Stat @route="leases.detail" @model="7" @icon="$" @label="L" @value="V" @delta="D" @variant="danger" data-test-mode="link">
        <:icon>I</:icon>
        <:content>C</:content>
      </Woven::Stat>
    `);

    assert.dom(`[data-test-mode="a"] ${ICON}`).hasText('$');
    assert.dom(`[data-test-mode="a"] ${DELTA}`).hasClass('success');
    assert.dom(`[data-test-mode="a"] ${CONTENT}`).hasText('C');
    assert.dom(`[data-test-mode="link"] ${ICON}`).hasText('I');
    assert.dom(`[data-test-mode="link"] ${LABEL}`).hasText('L');
    assert.dom(`[data-test-mode="link"] ${DELTA}`).hasClass('danger');
    assert.dom(`[data-test-mode="link"] ${CONTENT}`).hasText('C');
  });
});
