import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TEXT = '[data-test-wu-text]';

module('Integration | Component | woven/text', function (hooks) {
  setupRenderingTest(hooks);

  test('renders @text in a p with the kit text class', async function (assert) {
    await render(hbs`<Woven::Text @text="Hello" />`);

    assert.strictEqual(this.element.querySelector(TEXT).tagName, 'P');
    assert.dom(TEXT).hasAttribute('class', 'wu-text');
    assert.dom(TEXT).hasText('Hello');
  });

  test('the default block wins over @text', async function (assert) {
    await render(hbs`<Woven::Text @text="Ignored"><b data-test-own>Body</b></Woven::Text>`);

    assert.dom(`${TEXT} [data-test-own]`).hasText('Body');
    assert.dom(TEXT).doesNotIncludeText('Ignored');
  });

  test('@tag span renders a span, with the block too', async function (assert) {
    await render(hbs`<Woven::Text @tag="span" @text="Inline" />`);
    assert.strictEqual(this.element.querySelector(TEXT).tagName, 'SPAN');
    assert.dom(TEXT).hasText('Inline');

    await render(hbs`<Woven::Text @tag="span">Block</Woven::Text>`);
    assert.strictEqual(this.element.querySelector(TEXT).tagName, 'SPAN');
    assert.dom(TEXT).hasText('Block');
  });

  test('@tag p and unknown tags render a p', async function (assert) {
    for (const tag of ['p', 'div', 'h1']) {
      this.set('tag', tag);
      await render(hbs`<Woven::Text @tag={{this.tag}} @text="T" />`);
      assert.strictEqual(this.element.querySelector(TEXT).tagName, 'P', `${tag} renders p`);
    }
  });

  test('sizes map to kit and core classes', async function (assert) {
    const cases = { xs: 'text-xs', sm: 'sm', lg: 'lg', xl: 'text-xl' };
    for (const [size, cls] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Text @size={{this.size}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', `wu-text ${cls}`, `${size} renders ${cls}`);
    }
  });

  test('md and unknown sizes render the default text', async function (assert) {
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Text @size={{this.size}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', 'wu-text', `${size} renders the default`);
    }
  });

  test('@muted adds muted', async function (assert) {
    await render(hbs`<Woven::Text @muted={{true}} @text="T" />`);
    assert.dom(TEXT).hasAttribute('class', 'wu-text muted');

    await render(hbs`<Woven::Text @muted={{false}} @text="T" />`);
    assert.dom(TEXT).doesNotHaveClass('muted');
  });

  test('@subtle adds text-subtle', async function (assert) {
    await render(hbs`<Woven::Text @subtle={{true}} @text="T" />`);
    assert.dom(TEXT).hasAttribute('class', 'wu-text text-subtle');

    await render(hbs`<Woven::Text @subtle={{false}} @text="T" />`);
    assert.dom(TEXT).doesNotHaveClass('text-subtle');
  });

  test('variants map to core text color classes', async function (assert) {
    const cases = {
      brand: 'text-brand',
      secondary: 'text-gray',
      success: 'text-success',
      warning: 'text-warning',
      danger: 'text-danger',
      info: 'text-info',
    };
    for (const [variant, cls] of Object.entries(cases)) {
      this.set('variant', variant);
      await render(hbs`<Woven::Text @variant={{this.variant}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', `wu-text ${cls}`, `${variant} renders ${cls}`);
    }
  });

  test('an unknown variant adds no color class', async function (assert) {
    await render(hbs`<Woven::Text @variant="primary" @text="T" />`);

    assert.dom(TEXT).hasAttribute('class', 'wu-text');
  });

  test('known weights add font classes, unknown weights add none', async function (assert) {
    for (const weight of ['normal', 'medium', 'semibold', 'bold']) {
      this.set('weight', weight);
      await render(hbs`<Woven::Text @weight={{this.weight}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', `wu-text font-${weight}`, `${weight} renders font-${weight}`);
    }
    await render(hbs`<Woven::Text @weight="heavy" @text="T" />`);
    assert.dom(TEXT).hasAttribute('class', 'wu-text');
  });

  test('@truncate adds truncate', async function (assert) {
    await render(hbs`<Woven::Text @truncate={{true}} @text="T" />`);
    assert.dom(TEXT).hasAttribute('class', 'wu-text truncate');

    await render(hbs`<Woven::Text @truncate={{false}} @text="T" />`);
    assert.dom(TEXT).doesNotHaveClass('truncate');
  });

  test('@clamp 2 and 3 add line clamps, as number or string', async function (assert) {
    for (const clamp of [2, 3, '2']) {
      this.set('clamp', clamp);
      await render(hbs`<Woven::Text @clamp={{this.clamp}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', `wu-text truncate-${clamp}`, `clamp ${clamp}`);
    }
  });

  test('other @clamp values add nothing', async function (assert) {
    for (const clamp of [1, 4, 'many']) {
      this.set('clamp', clamp);
      await render(hbs`<Woven::Text @clamp={{this.clamp}} @text="T" />`);
      assert.dom(TEXT).hasAttribute('class', 'wu-text', `clamp ${clamp} is ignored`);
    }
  });

  test('all modifiers combine in a fixed order', async function (assert) {
    await render(
      hbs`<Woven::Text @size="lg" @muted={{true}} @subtle={{true}} @variant="danger" @weight="bold" @truncate={{true}} @clamp={{3}} @text="T" />`,
    );

    assert
      .dom(TEXT)
      .hasAttribute('class', 'wu-text lg muted text-subtle text-danger font-bold truncate truncate-3');
  });

  test('...attributes land on the element in both tags', async function (assert) {
    await render(hbs`
      <Woven::Text @text="T" class="extra" data-test-x="p" />
      <Woven::Text @tag="span" @text="T" class="extra" data-test-x="span" />
    `);

    for (const tag of ['p', 'span']) {
      assert.dom(`${tag}${TEXT}[data-test-x="${tag}"]`).hasClass('extra');
      assert.dom(`${tag}${TEXT}[data-test-x="${tag}"]`).hasClass('wu-text');
    }
  });
});
