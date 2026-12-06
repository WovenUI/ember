import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-checkbox]';
const INPUT = '[data-test-wu-checkbox-input]';
const LABEL = '[data-test-wu-checkbox-label]';

module('Integration | Component | woven/checkbox', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a native checkbox inside the kit label', async function (assert) {
    await render(hbs`<Woven::Checkbox />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-checkbox');
    assert.strictEqual(document.querySelector(ROOT).tagName, 'LABEL');
    assert.dom(`${ROOT} > ${INPUT}`).hasAttribute('type', 'checkbox');
    assert.dom(INPUT).hasClass('wu-checkbox-input');
  });

  test('@label renders the kit label text, and no label part without it', async function (assert) {
    await render(hbs`<Woven::Checkbox @label="Include archived" />`);
    assert.dom(LABEL).hasText('Include archived');
    assert.dom(LABEL).hasClass('wu-checkbox-label');

    await render(hbs`<Woven::Checkbox />`);
    assert.dom(LABEL).doesNotExist();
  });

  test('@checked sets the checked state both ways', async function (assert) {
    this.set('checked', true);
    await render(hbs`<Woven::Checkbox @checked={{this.checked}} />`);
    assert.dom(INPUT).isChecked();

    this.set('checked', false);
    assert.dom(INPUT).isNotChecked();
  });

  test('@value lands on the native value attribute', async function (assert) {
    await render(hbs`<Woven::Checkbox @value="archived" />`);

    assert.dom(INPUT).hasAttribute('value', 'archived');
  });

  test('@disabled disables the input both ways', async function (assert) {
    this.set('disabled', true);
    await render(hbs`<Woven::Checkbox @disabled={{this.disabled}} />`);
    assert.dom(INPUT).isDisabled();

    this.set('disabled', false);
    assert.dom(INPUT).isNotDisabled();
  });

  test('@indeterminate sets the DOM property on insert and on change', async function (assert) {
    this.set('mixed', true);
    await render(hbs`<Woven::Checkbox @indeterminate={{this.mixed}} />`);
    const input = document.querySelector(INPUT);
    assert.true(input.indeterminate, 'set on insert');
    assert.dom(INPUT).doesNotHaveAttribute('indeterminate', 'a property, not an attribute');

    this.set('mixed', false);
    assert.false(input.indeterminate, 'cleared on update');

    this.set('mixed', true);
    assert.true(input.indeterminate, 'set again on update');
  });

  test('sizes fold into sm and lg; md and unknown sizes render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Checkbox @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', `wu-checkbox ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Checkbox @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-checkbox', `${size} renders the default`);
    }
  });

  test('@required sets aria-required both ways', async function (assert) {
    this.set('required', true);
    await render(hbs`<Woven::Checkbox @required={{this.required}} />`);
    assert.dom(INPUT).hasAttribute('aria-required', 'true');

    this.set('required', false);
    assert.dom(INPUT).doesNotHaveAttribute('aria-required');
  });

  test('@status error sets data-wu-status and aria-invalid', async function (assert) {
    await render(hbs`<Woven::Checkbox @status="error" />`);

    assert.dom(INPUT).hasAttribute('data-wu-status', 'error');
    assert.dom(INPUT).hasAttribute('aria-invalid', 'true');
  });

  test('@status warning and success set data-wu-status without aria-invalid', async function (assert) {
    for (const status of ['warning', 'success']) {
      this.set('status', status);
      await render(hbs`<Woven::Checkbox @status={{this.status}} />`);
      assert.dom(INPUT).hasAttribute('data-wu-status', status);
      assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
    }
  });

  test('an unknown or missing status sets nothing', async function (assert) {
    await render(hbs`<Woven::Checkbox @status="nope" />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');

    await render(hbs`<Woven::Checkbox />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
  });

  test('@invalid aliases error and @valid aliases success', async function (assert) {
    await render(hbs`<Woven::Checkbox @invalid={{true}} />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'error');
    assert.dom(INPUT).hasAttribute('aria-invalid', 'true');

    await render(hbs`<Woven::Checkbox @valid={{true}} />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'success');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
  });

  test('@status wins over @invalid and @valid', async function (assert) {
    await render(hbs`<Woven::Checkbox @status="warning" @invalid={{true}} @valid={{true}} />`);

    assert.dom(INPUT).hasAttribute('data-wu-status', 'warning');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
  });

  test('aria-invalid flips off when the status leaves error', async function (assert) {
    this.set('invalid', true);
    await render(hbs`<Woven::Checkbox @invalid={{this.invalid}} />`);
    assert.dom(INPUT).hasAttribute('aria-invalid', 'true');

    this.set('invalid', false);
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
  });

  test('@describedBy lands on the input', async function (assert) {
    await render(hbs`<Woven::Checkbox @describedBy="help-1" />`);

    assert.dom(INPUT).hasAttribute('aria-describedby', 'help-1');
  });

  test('@onChange receives the new checked value and the change event', async function (assert) {
    this.calls = [];
    this.onChange = (...args) => this.calls.push(args);
    await render(hbs`<Woven::Checkbox @checked={{false}} @onChange={{this.onChange}} />`);

    await click(INPUT);

    assert.strictEqual(this.calls.length, 1);
    assert.true(this.calls[0][0], 'first argument is the new checked value');
    assert.true(this.calls[0][1] instanceof Event, 'second argument is the event');
    assert.strictEqual(this.calls[0][1].type, 'change');
  });

  test('@onChange reports false when unchecking', async function (assert) {
    this.calls = [];
    this.onChange = (...args) => this.calls.push(args);
    await render(hbs`<Woven::Checkbox @checked={{true}} @onChange={{this.onChange}} />`);

    await click(INPUT);

    assert.false(this.calls[0][0]);
  });

  test('a change without @onChange does not throw', async function (assert) {
    await render(hbs`<Woven::Checkbox />`);
    await click(INPUT);

    assert.dom(INPUT).exists();
  });

  test('attributes land on the label element, not on the input', async function (assert) {
    await render(hbs`<Woven::Checkbox class="extra" data-test-x />`);

    assert.dom(ROOT).hasClass('extra');
    assert.dom(ROOT).hasClass('wu-checkbox');
    assert.dom(ROOT).hasAttribute('data-test-x');
    assert.dom(INPUT).doesNotHaveAttribute('data-test-x');
    assert.dom(INPUT).doesNotHaveClass('extra');
  });

  test('aria-label and aria-labelledby move from the label to the input', async function (assert) {
    this.name = 'Select row';
    await render(hbs`<Woven::Checkbox aria-label={{this.name}} aria-labelledby="row-1" />`);

    assert.dom(INPUT).hasAttribute('aria-label', 'Select row');
    assert.dom(INPUT).hasAttribute('aria-labelledby', 'row-1');
    assert.dom(ROOT).doesNotHaveAttribute('aria-label');
    assert.dom(ROOT).doesNotHaveAttribute('aria-labelledby');

    this.set('name', 'Select unit');
    await settled();
    assert.dom(INPUT).hasAttribute('aria-label', 'Select unit', 'an update follows to the input');
    assert.dom(ROOT).doesNotHaveAttribute('aria-label');
  });
});
