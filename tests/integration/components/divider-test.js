import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const DIVIDER = '[data-test-wu-divider]';
const LABEL = '[data-test-wu-divider-label]';

module('Integration | Component | woven/divider', function (hooks) {
  setupRenderingTest(hooks);

  test('without a label it renders an hr with the kit class', async function (assert) {
    await render(hbs`<Woven::Divider />`);

    assert.strictEqual(document.querySelector(DIVIDER).tagName, 'HR');
    assert.dom(DIVIDER).hasAttribute('class', 'wu-divider');
    assert.dom(DIVIDER).doesNotHaveAttribute('aria-orientation');
    assert.dom(LABEL).doesNotExist();
  });

  test('@dashed adds the kit dashed modifier both ways', async function (assert) {
    this.set('dashed', true);
    await render(hbs`<Woven::Divider @dashed={{this.dashed}} />`);
    assert.dom(DIVIDER).hasAttribute('class', 'wu-divider dashed');

    this.set('dashed', false);
    assert.dom(DIVIDER).hasAttribute('class', 'wu-divider');
  });

  test('@vertical sets aria-orientation on the hr both ways', async function (assert) {
    this.set('vertical', true);
    await render(hbs`<Woven::Divider @vertical={{this.vertical}} />`);
    assert.dom(DIVIDER).hasAttribute('aria-orientation', 'vertical');

    this.set('vertical', false);
    assert.dom(DIVIDER).doesNotHaveAttribute('aria-orientation');
  });

  test('@label renders a div with the label span and no whitespace around it', async function (assert) {
    await render(hbs`<Woven::Divider @label="or" />`);

    const divider = document.querySelector(DIVIDER);
    assert.strictEqual(divider.tagName, 'DIV');
    assert.dom(DIVIDER).hasAttribute('class', 'wu-divider');
    assert.dom(`${DIVIDER} > span${LABEL}`).hasText('or');
    assert.strictEqual(divider.childNodes.length, 1, 'the span is the only child node');
  });

  test('@dashed applies to a labeled divider too', async function (assert) {
    await render(hbs`<Woven::Divider @label="or" @dashed={{true}} />`);

    assert.dom(DIVIDER).hasAttribute('class', 'wu-divider dashed');
  });

  test('a default block wins over @label', async function (assert) {
    await render(hbs`<Woven::Divider @label="Ignored"><b data-test-custom>Today</b></Woven::Divider>`);

    assert.strictEqual(document.querySelector(DIVIDER).tagName, 'DIV');
    assert.dom(`${LABEL} [data-test-custom]`).hasText('Today');
    assert.dom(LABEL).hasText('Today');
  });

  test('@vertical has no effect on a labeled divider', async function (assert) {
    await render(hbs`<Woven::Divider @label="or" @vertical={{true}} />`);

    assert.dom(DIVIDER).doesNotHaveAttribute('aria-orientation');
  });

  test('attributes land on the hr', async function (assert) {
    await render(hbs`<Woven::Divider class="extra" data-test-x />`);

    assert.dom(DIVIDER).hasClass('wu-divider');
    assert.dom(DIVIDER).hasClass('extra');
    assert.dom(DIVIDER).hasAttribute('data-test-x');
  });

  test('attributes land on the labeled div', async function (assert) {
    await render(hbs`<Woven::Divider @label="or" class="extra" data-test-x />`);

    assert.dom(DIVIDER).hasClass('extra');
    assert.dom(DIVIDER).hasAttribute('data-test-x');
    assert.dom(LABEL).doesNotHaveAttribute('data-test-x');
  });
});
