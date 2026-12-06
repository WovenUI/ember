import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

// The plus sign's position proves the visual order, which textContent alone cannot.
function plusIsAfterDigits(element) {
  const text = element.firstChild ?? element;
  const range = document.createRange();
  const node = text.nodeType === Node.TEXT_NODE ? text : text.firstChild;
  range.setStart(node, 0);
  range.setEnd(node, 1);
  const first = range.getBoundingClientRect().left;
  range.setStart(node, node.length - 1);
  range.setEnd(node, node.length);
  const last = range.getBoundingClientRect().left;
  return last > first;
}

module('Integration | Component | woven/badge', function (hooks) {
  setupRenderingTest(hooks);

  test('a plain badge above @max reads 99+ in RTL', async function (assert) {
    await render(
      hbs`<div dir="rtl"><Woven::Badge @value={{120}} @max={{99}} /></div>`,
    );

    const badge = document.querySelector('[data-test-wu-badge]');
    assert.dom(badge).hasText('99+');
    assert.dom('[data-test-wu-badge] bdi').hasAttribute('dir', 'ltr');
    assert.true(plusIsAfterDigits(badge.querySelector('bdi')));
  });

  test('a plain badge at or under @max and a text label are not wrapped', async function (assert) {
    await render(hbs`<div dir="rtl">
      <Woven::Badge @value={{7}} @max={{99}} class="under" />
      <Woven::Badge @text="جديد" @max={{99}} class="label" />
    </div>`);

    assert.dom('.under').hasText('7');
    assert.dom('.under bdi').doesNotExist();
    assert.dom('.label').hasText('جديد');
    assert.dom('.label bdi').doesNotExist();
  });

  test('a count badge above @max reads 99+ in RTL', async function (assert) {
    await render(
      hbs`<div dir="rtl"><Woven::Badge @count={{true}} @value={{150}} @max={{99}} /></div>`,
    );

    assert.dom('[data-test-wu-badge]').hasText('99+');
    assert.true(
      plusIsAfterDigits(document.querySelector('[data-test-wu-badge] bdi')),
    );
  });

  test('@variant adds its role and an unknown value stays neutral', async function (assert) {
    await render(hbs`
      <Woven::Badge @variant="success" @text="Active" class="known" />
      <Woven::Badge @variant="secondary" @text="Draft" class="unknown" />
    `);

    assert.dom('.known').hasClass('wu-badge').hasClass('success');
    assert.dom('.unknown').hasClass('wu-badge').doesNotHaveClass('secondary');
  });

  test('@solid adds the solid modifier to the inline pill', async function (assert) {
    await render(hbs`<Woven::Badge @solid={{true}} @text="New" />`);

    assert.dom('[data-test-wu-badge]').hasClass('wu-badge').hasClass('solid');
  });

  test('@isDot renders a dot with no value', async function (assert) {
    await render(hbs`<Woven::Badge @isDot={{true}} @variant="danger" @value={{4}} />`);

    assert.dom('[data-test-wu-badge]').hasClass('wu-dot').hasClass('danger');
    assert.dom('[data-test-wu-badge]').hasNoText();
  });

  test('the block form pins a danger corner bubble to the content', async function (assert) {
    await render(hbs`
      <Woven::Badge @value={{3}}>
        <button type="button" class="anchor">Inbox</button>
      </Woven::Badge>
    `);

    assert.dom('[data-test-wu-badge-wrap]').hasClass('wu-badge-host');
    assert.dom('[data-test-wu-badge-wrap] .anchor').hasText('Inbox');
    assert
      .dom('[data-test-wu-badge-wrap] [data-test-wu-badge]')
      .hasClass('corner')
      .hasClass('danger')
      .hasText('3');
  });

  test('@hidden hides the corner bubble and keeps the content', async function (assert) {
    await render(hbs`
      <Woven::Badge @value={{3}} @hidden={{true}}>
        <span class="anchor">Inbox</span>
      </Woven::Badge>
    `);

    assert.dom('[data-test-wu-badge-wrap] .anchor').exists();
    assert.dom('[data-test-wu-badge]').doesNotExist();
  });
});
