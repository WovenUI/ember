import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ICON = '[data-test-wu-icon]';

module('Integration | Component | woven/icon', function (hooks) {
  setupRenderingTest(hooks);

  test('@icon renders the phosphor classes and names the icon', async function (assert) {
    await render(hbs`<Woven::Icon @icon="trash" />`);

    assert.strictEqual(document.querySelector(ICON).tagName, 'I');
    assert.dom(ICON).hasAttribute('class', 'ph ph-trash');
    assert.dom(ICON).hasAttribute('role', 'img');
    assert.dom(ICON).hasAttribute('aria-label', 'trash');
  });

  test('size and color default to 1em and currentColor', async function (assert) {
    await render(hbs`<Woven::Icon @icon="trash" />`);

    assert.dom(ICON).hasAttribute('style', 'font-size: 1em; color: currentColor;');
  });

  test('@size and @color land in the inline style', async function (assert) {
    await render(hbs`<Woven::Icon @icon="trash" @size="24px" @color="red" />`);

    assert.dom(ICON).hasAttribute('style', 'font-size: 24px; color: red;');
  });

  test('icons named left or right flip in RTL by default', async function (assert) {
    for (const name of ['caret-left', 'arrow-right', 'left', 'arrow-left-up']) {
      this.set('name', name);
      await render(hbs`<Woven::Icon @icon={{this.name}} />`);
      assert.dom(ICON).hasAttribute('class', `ph ph-${name} flip-rtl`, `${name} flips`);
    }
  });

  test('names that only contain left or right as part of a word do not flip', async function (assert) {
    for (const name of ['copyright', 'leftover', 'house']) {
      this.set('name', name);
      await render(hbs`<Woven::Icon @icon={{this.name}} />`);
      assert.dom(ICON).hasAttribute('class', `ph ph-${name}`, `${name} does not flip`);
    }
  });

  test('@flip overrides the name both ways', async function (assert) {
    await render(hbs`<Woven::Icon @icon="caret-left" @flip={{false}} />`);
    assert.dom(ICON).hasAttribute('class', 'ph ph-caret-left');

    await render(hbs`<Woven::Icon @icon="paper-plane" @flip={{true}} />`);
    assert.dom(ICON).hasAttribute('class', 'ph ph-paper-plane flip-rtl');
  });

  test('attributes land on the icon and can replace the label', async function (assert) {
    await render(hbs`<Woven::Icon @icon="trash" class="extra" aria-label="Delete" data-test-x />`);

    assert.dom(ICON).hasClass('ph');
    assert.dom(ICON).hasClass('extra');
    assert.dom(ICON).hasAttribute('data-test-x');
    assert.dom(ICON).hasAttribute('aria-label', 'Delete');
  });
});
