import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { fillIn, render, triggerEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const AREA = '[data-test-wu-textarea]';

module('Integration | Component | woven/textarea', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a textarea with the kit class and three rows by default', async function (assert) {
    await render(hbs`<Woven::Textarea />`);

    assert.strictEqual(this.element.querySelector(AREA).tagName, 'TEXTAREA');
    assert.dom(AREA).hasAttribute('class', 'wu-textarea');
    assert.dom(AREA).hasAttribute('rows', '3');
    assert.dom(AREA).doesNotHaveAttribute('style');
    assert.dom(AREA).doesNotHaveAttribute('aria-invalid');
    assert.dom(AREA).doesNotHaveAttribute('data-wu-status');
  });

  test('@rows sets the row count', async function (assert) {
    await render(hbs`<Woven::Textarea @rows={{6}} />`);

    assert.dom(AREA).hasAttribute('rows', '6');
  });

  test('@value fills the textarea and follows updates', async function (assert) {
    this.set('value', 'First');
    await render(hbs`<Woven::Textarea @value={{this.value}} />`);
    assert.dom(AREA).hasValue('First');

    this.set('value', 'Second');
    assert.dom(AREA).hasValue('Second');
  });

  test('@placeholder and @maxlength reach the textarea', async function (assert) {
    await render(hbs`<Woven::Textarea @placeholder="Notes" @maxlength={{140}} />`);

    assert.dom(AREA).hasAttribute('placeholder', 'Notes');
    assert.dom(AREA).hasAttribute('maxlength', '140');
  });

  test('@disabled disables the textarea, both ways', async function (assert) {
    await render(hbs`<Woven::Textarea @disabled={{true}} />`);
    assert.dom(AREA).isDisabled();

    await render(hbs`<Woven::Textarea @disabled={{false}} />`);
    assert.dom(AREA).isNotDisabled();
  });

  test('@readonly sets readonly, both ways', async function (assert) {
    await render(hbs`<Woven::Textarea @readonly={{true}} />`);
    assert.dom(AREA).hasAttribute('readonly');

    await render(hbs`<Woven::Textarea @readonly={{false}} />`);
    assert.dom(AREA).doesNotHaveAttribute('readonly');
  });

  test('@resize writes a resize style for known values', async function (assert) {
    for (const resize of ['none', 'both', 'horizontal', 'vertical']) {
      this.set('resize', resize);
      await render(hbs`<Woven::Textarea @resize={{this.resize}} />`);
      assert.dom(AREA).hasAttribute('style', `resize: ${resize}`, `${resize} is written`);
    }
  });

  test('an unknown @resize writes no style', async function (assert) {
    await render(hbs`<Woven::Textarea @resize="diagonal" />`);

    assert.dom(AREA).doesNotHaveAttribute('style');
  });

  test('@status error sets data-wu-status and aria-invalid', async function (assert) {
    await render(hbs`<Woven::Textarea @status="error" />`);

    assert.dom(AREA).hasAttribute('data-wu-status', 'error');
    assert.dom(AREA).hasAttribute('aria-invalid', 'true');
  });

  test('@status warning and success set data-wu-status without aria-invalid', async function (assert) {
    for (const status of ['warning', 'success']) {
      this.set('status', status);
      await render(hbs`<Woven::Textarea @status={{this.status}} />`);
      assert.dom(AREA).hasAttribute('data-wu-status', status);
      assert.dom(AREA).doesNotHaveAttribute('aria-invalid', `${status} is not invalid`);
    }
  });

  test('an unknown @status sets nothing', async function (assert) {
    await render(hbs`<Woven::Textarea @status="nonsense" />`);

    assert.dom(AREA).doesNotHaveAttribute('data-wu-status');
    assert.dom(AREA).doesNotHaveAttribute('aria-invalid');
  });

  test('@invalid aliases error and @valid aliases success', async function (assert) {
    await render(hbs`<Woven::Textarea @invalid={{true}} />`);
    assert.dom(AREA).hasAttribute('data-wu-status', 'error');
    assert.dom(AREA).hasAttribute('aria-invalid', 'true');

    await render(hbs`<Woven::Textarea @valid={{true}} />`);
    assert.dom(AREA).hasAttribute('data-wu-status', 'success');
    assert.dom(AREA).doesNotHaveAttribute('aria-invalid');
  });

  test('@status wins over @invalid, and @invalid wins over @valid', async function (assert) {
    await render(hbs`<Woven::Textarea @status="warning" @invalid={{true}} />`);
    assert.dom(AREA).hasAttribute('data-wu-status', 'warning');

    await render(hbs`<Woven::Textarea @invalid={{true}} @valid={{true}} />`);
    assert.dom(AREA).hasAttribute('data-wu-status', 'error');
  });

  test('@onInput receives the value and the event', async function (assert) {
    const calls = [];
    this.onInput = (value, event) => calls.push([value, event.type]);
    await render(hbs`<Woven::Textarea @onInput={{this.onInput}} />`);

    await fillIn(AREA, 'Hello');

    assert.deepEqual(calls, [['Hello', 'input']]);
  });

  test('@onChange receives the value and the event', async function (assert) {
    const calls = [];
    this.onChange = (value, event) => calls.push([value, event.type]);
    await render(hbs`<Woven::Textarea @onChange={{this.onChange}} />`);

    this.element.querySelector(AREA).value = 'Done';
    await triggerEvent(AREA, 'change');

    assert.deepEqual(calls, [['Done', 'change']]);
  });

  test('typing without callbacks does not throw', async function (assert) {
    await render(hbs`<Woven::Textarea />`);

    await fillIn(AREA, 'Free');

    assert.dom(AREA).hasValue('Free');
  });

  test('@size is accepted and ignored', async function (assert) {
    await render(hbs`<Woven::Textarea @size="lg" />`);

    assert.dom(AREA).hasAttribute('class', 'wu-textarea');
  });

  test('...attributes land on the textarea', async function (assert) {
    await render(hbs`<Woven::Textarea class="extra" data-test-x rows="9" />`);

    assert.dom(AREA).hasClass('extra');
    assert.dom(AREA).hasClass('wu-textarea');
    assert.dom(AREA).hasAttribute('data-test-x');
    assert.dom(AREA).hasAttribute('rows', '9', 'a passed attribute wins');
  });
});
