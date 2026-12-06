import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TITLE = '[data-test-wu-title]';

module('Integration | Component | woven/title', function (hooks) {
  setupRenderingTest(hooks);

  test('renders @text in an h2 with the lg kit size by default', async function (assert) {
    await render(hbs`<Woven::Title @text="Leases" />`);

    assert.strictEqual(this.element.querySelector(TITLE).tagName, 'H2');
    assert.dom(TITLE).hasAttribute('class', 'wu-title lg');
    assert.dom(TITLE).hasText('Leases');
  });

  test('the default block wins over @text', async function (assert) {
    await render(hbs`<Woven::Title @text="Ignored"><b data-test-own>Own</b></Woven::Title>`);

    assert.dom(`${TITLE} [data-test-own]`).hasText('Own');
    assert.dom(TITLE).doesNotIncludeText('Ignored');
  });

  test('@tag renders every heading level, with @text and with a block', async function (assert) {
    for (const tag of ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']) {
      this.set('tag', tag);
      await render(hbs`<Woven::Title @tag={{this.tag}} @text="T" />`);
      assert.strictEqual(this.element.querySelector(TITLE).tagName, tag.toUpperCase(), `${tag} with @text`);
      assert.dom(TITLE).hasText('T');

      await render(hbs`<Woven::Title @tag={{this.tag}}>B</Woven::Title>`);
      assert.strictEqual(this.element.querySelector(TITLE).tagName, tag.toUpperCase(), `${tag} with a block`);
      assert.dom(TITLE).hasText('B');
    }
  });

  test('an unknown @tag renders an h2', async function (assert) {
    for (const tag of ['p', 'h7', 'div']) {
      this.set('tag', tag);
      await render(hbs`<Woven::Title @tag={{this.tag}} @text="T" />`);
      assert.strictEqual(this.element.querySelector(TITLE).tagName, 'H2', `${tag} renders h2`);
    }
  });

  test('sizes map onto kit sizes by rendered font size', async function (assert) {
    const cases = {
      xs: 'wu-title sm',
      sm: 'wu-title sm',
      md: 'wu-title sm',
      lg: 'wu-title sm',
      xl: 'wu-title',
      '2xl': 'wu-title lg',
      '3xl': 'wu-title xl',
    };
    for (const [size, classes] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Title @size={{this.size}} @text="T" />`);
      assert.dom(TITLE).hasAttribute('class', classes, `${size} renders ${classes}`);
    }
  });

  test('an unknown size renders the default lg', async function (assert) {
    await render(hbs`<Woven::Title @size="huge" @text="T" />`);

    assert.dom(TITLE).hasAttribute('class', 'wu-title lg');
  });

  test('known weights add font classes, unknown weights add none', async function (assert) {
    for (const weight of ['normal', 'medium', 'semibold', 'bold']) {
      this.set('weight', weight);
      await render(hbs`<Woven::Title @size="xl" @weight={{this.weight}} @text="T" />`);
      assert.dom(TITLE).hasAttribute('class', `wu-title font-${weight}`, `${weight} renders font-${weight}`);
    }
    await render(hbs`<Woven::Title @size="xl" @weight="black" @text="T" />`);
    assert.dom(TITLE).hasAttribute('class', 'wu-title');
  });

  test('@truncate adds truncate, both ways', async function (assert) {
    await render(hbs`<Woven::Title @truncate={{true}} @text="T" />`);
    assert.dom(TITLE).hasAttribute('class', 'wu-title lg truncate');

    await render(hbs`<Woven::Title @truncate={{false}} @text="T" />`);
    assert.dom(TITLE).doesNotHaveClass('truncate');
  });

  test('size, weight and truncate combine in a fixed order', async function (assert) {
    await render(hbs`<Woven::Title @size="3xl" @weight="bold" @truncate={{true}} @text="T" />`);

    assert.dom(TITLE).hasAttribute('class', 'wu-title xl font-bold truncate');
  });

  test('...attributes land on the heading for every tag', async function (assert) {
    for (const tag of ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']) {
      this.set('tag', tag);
      await render(hbs`<Woven::Title @tag={{this.tag}} @text="T" class="extra" data-test-x />`);
      assert.dom(TITLE).hasClass('extra', `${tag} takes the class`);
      assert.dom(TITLE).hasClass('wu-title');
      assert.dom(TITLE).hasAttribute('data-test-x');
    }
  });
});
