import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled, triggerEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-radio]';
const INPUT = '[data-test-wu-radio-input]';
const LABEL = '[data-test-wu-radio-label]';

module('Integration | Component | woven/radio', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.calls = [];
    this.onChange = (...args) => this.calls.push(args);
  });

  test('it renders a label wrapping a native radio', async function (assert) {
    await render(hbs`<Woven::Radio @name="plan" @value="a" @label="A" />`);

    assert.dom(`label${ROOT}`).hasAttribute('class', 'wu-radio');
    assert.dom(`${ROOT} > input${INPUT}`).hasAttribute('type', 'radio');
    assert.dom(INPUT).hasClass('wu-radio-input');
  });

  test('@name and @value are written to the input', async function (assert) {
    await render(hbs`<Woven::Radio @name="plan" @value="monthly" @label="Monthly" />`);

    assert.dom(INPUT).hasAttribute('name', 'plan');
    assert.dom(INPUT).hasValue('monthly');
  });

  test('@checked drives the checked state both ways', async function (assert) {
    this.set('checked', true);
    await render(hbs`<Woven::Radio @name="plan" @value="a" @checked={{this.checked}} @label="A" />`);
    assert.dom(INPUT).isChecked();

    this.set('checked', false);
    await settled();
    assert.dom(INPUT).isNotChecked();
  });

  test('@label renders the kit label', async function (assert) {
    await render(hbs`<Woven::Radio @name="plan" @value="a" @label="Rented" />`);

    assert.dom(`span${LABEL}`).hasClass('wu-radio-label').hasText('Rented');
  });

  test('the default block wins over @label', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="plan" @value="a" @label="Ignored"><strong data-test-own>Villa</strong></Woven::Radio>
    `);

    assert.dom(`${LABEL} [data-test-own]`).hasText('Villa');
    assert.dom(LABEL).doesNotIncludeText('Ignored');
  });

  test('no label and no block render no label span', async function (assert) {
    await render(hbs`<Woven::Radio @name="plan" @value="a" aria-label="A" />`);

    assert.dom(LABEL).doesNotExist();
  });

  test('@disabled disables the input both ways', async function (assert) {
    this.set('disabled', true);
    await render(hbs`<Woven::Radio @name="plan" @value="a" @label="A" @disabled={{this.disabled}} />`);
    assert.dom(INPUT).isDisabled();

    this.set('disabled', false);
    await settled();
    assert.dom(INPUT).isNotDisabled();
  });

  test('sizes fold into sm and lg, and md or unknown render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Radio @size={{this.size}} @name="p" @value="a" @label="A" />`);
      assert.dom(ROOT).hasAttribute('class', `wu-radio ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Radio @size={{this.size}} @name="p" @value="a" @label="A" />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-radio', `${size} renders the default`);
    }
  });

  test('@status is written as data-wu-status on the input, without aria-invalid', async function (assert) {
    for (const status of ['error', 'warning', 'success']) {
      this.set('status', status);
      await render(hbs`<Woven::Radio @status={{this.status}} @name="p" @value="a" @label="A" />`);
      assert.dom(INPUT).hasAttribute('data-wu-status', status);
      assert.dom(INPUT).doesNotHaveAttribute('aria-invalid', `${status} leaves aria-invalid to the group`);
    }
  });

  test('an unknown status and no status write nothing', async function (assert) {
    await render(hbs`<Woven::Radio @status="danger" @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');

    await render(hbs`<Woven::Radio @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
  });

  test('@invalid and @valid alias error and success, and @status wins', async function (assert) {
    await render(hbs`<Woven::Radio @invalid={{true}} @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'error');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');

    await render(hbs`<Woven::Radio @valid={{true}} @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'success');

    await render(hbs`<Woven::Radio @status="warning" @invalid={{true}} @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'warning');
  });

  test('@describedBy is written as aria-describedby', async function (assert) {
    await render(hbs`<Woven::Radio @describedBy="hint-1" @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).hasAttribute('aria-describedby', 'hint-1');

    await render(hbs`<Woven::Radio @name="p" @value="a" @label="A" />`);
    assert.dom(INPUT).doesNotHaveAttribute('aria-describedby');
  });

  test('@onChange receives the value and the event when the radio becomes checked', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="p" @value="rented" @label="Rented" @onChange={{this.onChange}} />
    `);

    await click(INPUT);

    assert.strictEqual(this.calls.length, 1);
    const [value, event] = this.calls[0];
    assert.strictEqual(value, 'rented');
    assert.strictEqual(event.type, 'change');
    assert.strictEqual(event.target, document.querySelector(INPUT));
  });

  test('clicking the label checks the radio and reports it', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="p" @value="a" @label="A" @onChange={{this.onChange}} />
    `);

    await click(LABEL);

    assert.dom(INPUT).isChecked();
    assert.deepEqual(this.calls.map(([value]) => value), ['a']);
  });

  test('a change while unchecked does not report', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="p" @value="a" @label="A" @onChange={{this.onChange}} />
    `);

    await triggerEvent(INPUT, 'change');

    assert.strictEqual(this.calls.length, 0);
  });

  test('a set reports the radio that was picked', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="type" @value="villa" @label="Villa" @onChange={{this.onChange}} data-test-villa />
      <Woven::Radio @name="type" @value="flat" @label="Flat" @onChange={{this.onChange}} data-test-flat />
    `);

    await click(`[data-test-flat] ${INPUT}`);
    await click(`[data-test-villa] ${INPUT}`);

    assert.deepEqual(this.calls.map(([value]) => value), ['flat', 'villa']);
  });

  test('a disabled radio does not report', async function (assert) {
    await render(hbs`
      <Woven::Radio @name="p" @value="a" @label="A" @disabled={{true}} @onChange={{this.onChange}} />
    `);

    await click(LABEL);

    assert.dom(INPUT).isNotChecked();
    assert.strictEqual(this.calls.length, 0);
  });

  test('a change without @onChange does not throw', async function (assert) {
    await render(hbs`<Woven::Radio @name="p" @value="a" @label="A" />`);

    await click(INPUT);

    assert.dom(INPUT).isChecked();
  });

  test('...attributes land on the label', async function (assert) {
    await render(hbs`<Woven::Radio @name="p" @value="a" @label="A" class="custom" data-test-x="1" />`);

    assert.dom(ROOT).hasClass('wu-radio').hasClass('custom').hasAttribute('data-test-x', '1');
    assert.dom(INPUT).doesNotHaveAttribute('data-test-x');
  });
});
