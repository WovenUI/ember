import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TAG = '[data-test-wu-tag]';
const REMOVE = '[data-test-wu-tag-remove]';

module('Integration | Component | woven/tag', function (hooks) {
  setupRenderingTest(hooks);

  test('@text renders inside a span with the kit tag class', async function (assert) {
    await render(hbs`<Woven::Tag @text="Paid" />`);

    assert.strictEqual(this.element.querySelector(TAG).tagName, 'SPAN');
    assert.dom(TAG).hasAttribute('class', 'wu-tag');
    assert.dom(TAG).hasText('Paid');
  });

  test('the default block wins over @text', async function (assert) {
    await render(hbs`<Woven::Tag @text="Ignored"><b data-test-own>Rent</b></Woven::Tag>`);

    assert.dom(`${TAG} [data-test-own]`).hasText('Rent');
    assert.dom(TAG).doesNotIncludeText('Ignored');
  });

  test('variants map to kit modifiers', async function (assert) {
    const cases = {
      brand: 'brand',
      secondary: 'gray',
      success: 'success',
      warning: 'warning',
      danger: 'danger',
      info: 'info',
    };
    for (const [variant, modifier] of Object.entries(cases)) {
      this.set('variant', variant);
      await render(hbs`<Woven::Tag @variant={{this.variant}} @text="T" />`);
      assert.dom(TAG).hasAttribute('class', `wu-tag ${modifier}`, `${variant} renders ${modifier}`);
    }
  });

  test('an unknown variant renders the default tag', async function (assert) {
    await render(hbs`<Woven::Tag @variant="primary" @text="T" />`);

    assert.dom(TAG).hasAttribute('class', 'wu-tag');
  });

  test('no remove button unless @closable', async function (assert) {
    await render(hbs`<Woven::Tag @text="T" />`);

    assert.dom(REMOVE).doesNotExist();
  });

  test('@closable renders the kit remove button', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}} @text="Rent" />`);

    assert.dom(REMOVE).hasClass('wu-tag-remove');
    assert.dom(REMOVE).hasAttribute('type', 'button');
    assert.dom(REMOVE).isNotDisabled();
  });

  test('the remove button is named after @text', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}} @text="Rent" />`);

    assert.dom(REMOVE).hasAttribute('aria-label', 'Remove Rent');
  });

  test('without @text the remove button reads Remove tag', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}}>Rent</Woven::Tag>`);

    assert.dom(REMOVE).hasAttribute('aria-label', 'Remove tag');
  });

  test('@removeLabel wins over the generated name', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}} @text="Rent" @removeLabel="Clear filter" />`);

    assert.dom(REMOVE).hasAttribute('aria-label', 'Clear filter');
  });

  test('clicking remove calls @onClose with the click event', async function (assert) {
    const calls = [];
    this.onClose = (event) => calls.push(event);
    await render(hbs`<Woven::Tag @closable={{true}} @text="Rent" @onClose={{this.onClose}} />`);

    await click(REMOVE);

    assert.strictEqual(calls.length, 1);
    assert.strictEqual(calls[0].type, 'click');
    assert.strictEqual(calls[0].target, this.element.querySelector(REMOVE));
  });

  test('clicking remove without @onClose does not throw', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}} @text="Rent" />`);

    await click(REMOVE);

    assert.dom(TAG).exists();
  });

  test('@disabled disables the remove button', async function (assert) {
    await render(hbs`<Woven::Tag @closable={{true}} @disabled={{true}} @text="Rent" />`);

    assert.dom(REMOVE).isDisabled();
  });

  test('...attributes land on the span', async function (assert) {
    await render(hbs`<Woven::Tag @text="T" class="extra" data-test-x />`);

    assert.dom(TAG).hasClass('extra');
    assert.dom(TAG).hasClass('wu-tag');
    assert.dom(TAG).hasAttribute('data-test-x');
  });
});
