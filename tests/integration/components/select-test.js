import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, select, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const SELECT = '[data-test-wu-select]';
const OPTION = '[data-test-wu-select-option]';

function texts(selector) {
  return [...document.querySelectorAll(selector)].map((el) => el.textContent.trim());
}

module('Integration | Component | woven/select', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.calls = [];
    this.onChange = (...args) => this.calls.push(args);
    this.objects = [
      { value: 1, label: 'Dubai' },
      { value: 2, label: 'Abu Dhabi' },
    ];
  });

  test('it renders a native select with the kit class', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A" "B"}} />`);

    assert.dom(`select${SELECT}`).hasAttribute('class', 'wu-select');
  });

  test('string options use the string as value and label', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "Villa" "Flat"}} />`);

    assert.deepEqual(texts(OPTION), ['Villa', 'Flat']);
    const values = [...document.querySelectorAll(OPTION)].map((el) => el.value);
    assert.deepEqual(values, ['Villa', 'Flat']);
  });

  test('object options use value and label', async function (assert) {
    await render(hbs`<Woven::Select @options={{this.objects}} />`);

    assert.deepEqual(texts(OPTION), ['Dubai', 'Abu Dhabi']);
    const values = [...document.querySelectorAll(OPTION)].map((el) => el.value);
    assert.deepEqual(values, ['1', '2']);
  });

  test('no options render an empty select', async function (assert) {
    await render(hbs`<Woven::Select />`);

    assert.dom(SELECT).exists();
    assert.dom(OPTION).doesNotExist();
  });

  test('@value selects the option it strictly equals', async function (assert) {
    await render(hbs`<Woven::Select @options={{this.objects}} @value={{2}} />`);
    assert.dom(SELECT).hasValue('2');

    this.set('value', 1);
    await render(hbs`<Woven::Select @options={{this.objects}} @value={{this.value}} />`);
    assert.dom(SELECT).hasValue('1');
    this.set('value', 2);
    await settled();
    assert.dom(SELECT).hasValue('2', 'it follows a new value');
  });

  test('a string value does not match a numeric option', async function (assert) {
    await render(hbs`<Woven::Select @options={{this.objects}} @value="2" @placeholder="Pick" />`);

    assert.dom(SELECT).hasValue('', 'the placeholder stays selected');
  });

  test('@placeholder renders a disabled first option, selected while nothing matches', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A" "B"}} @placeholder="Choose a type" />`);

    const first = document.querySelector(SELECT).options[0];
    assert.strictEqual(first.textContent.trim(), 'Choose a type');
    assert.strictEqual(first.value, '');
    assert.true(first.disabled, 'the placeholder is disabled');
    assert.true(first.selected, 'and selected');
    assert.false(first.hasAttribute('data-test-wu-select-option'), 'it is not an option row');
  });

  test('the placeholder is not selected once a value matches', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A" "B"}} @value="B" @placeholder="Choose" />`);

    assert.false(document.querySelector(SELECT).options[0].selected);
    assert.dom(SELECT).hasValue('B');
  });

  test('no placeholder renders no extra option', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A" "B"}} />`);

    assert.strictEqual(document.querySelector(SELECT).options.length, 2);
  });

  test('@onChange receives the value as a string and the event', async function (assert) {
    await render(hbs`<Woven::Select @options={{this.objects}} @onChange={{this.onChange}} />`);

    await select(SELECT, '2');

    assert.strictEqual(this.calls.length, 1);
    const [value, event] = this.calls[0];
    assert.strictEqual(value, '2', 'the numeric option arrives as a string');
    assert.strictEqual(event.type, 'change');
    assert.strictEqual(event.target, document.querySelector(SELECT));
  });

  test('a change without @onChange does not throw', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A" "B"}} />`);

    await select(SELECT, 'B');

    assert.dom(SELECT).hasValue('B');
  });

  test('@disabled disables the select both ways', async function (assert) {
    this.set('disabled', true);
    await render(hbs`<Woven::Select @options={{array "A"}} @disabled={{this.disabled}} />`);
    assert.dom(SELECT).isDisabled();

    this.set('disabled', false);
    await settled();
    assert.dom(SELECT).isNotDisabled();
  });

  test('sizes fold into sm and lg, and md or unknown render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Select @size={{this.size}} @options={{array "A"}} />`);
      assert.dom(SELECT).hasAttribute('class', `wu-select ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Select @size={{this.size}} @options={{array "A"}} />`);
      assert.dom(SELECT).hasAttribute('class', 'wu-select', `${size} renders the default`);
    }
  });

  test('error status sets data-wu-status and aria-invalid', async function (assert) {
    this.set('status', 'error');
    await render(hbs`<Woven::Select @status={{this.status}} @options={{array "A"}} />`);
    assert.dom(SELECT).hasAttribute('data-wu-status', 'error');
    assert.dom(SELECT).hasAttribute('aria-invalid', 'true');

    this.set('status', null);
    await settled();
    assert.dom(SELECT).doesNotHaveAttribute('data-wu-status');
    assert.dom(SELECT).doesNotHaveAttribute('aria-invalid');
  });

  test('warning and success set data-wu-status without aria-invalid', async function (assert) {
    for (const status of ['warning', 'success']) {
      this.set('status', status);
      await render(hbs`<Woven::Select @status={{this.status}} @options={{array "A"}} />`);
      assert.dom(SELECT).hasAttribute('data-wu-status', status);
      assert.dom(SELECT).doesNotHaveAttribute('aria-invalid');
    }
  });

  test('an unknown status writes nothing', async function (assert) {
    await render(hbs`<Woven::Select @status="danger" @options={{array "A"}} />`);

    assert.dom(SELECT).doesNotHaveAttribute('data-wu-status');
    assert.dom(SELECT).doesNotHaveAttribute('aria-invalid');
  });

  test('@invalid and @valid alias error and success, and @status wins', async function (assert) {
    await render(hbs`<Woven::Select @invalid={{true}} @options={{array "A"}} />`);
    assert.dom(SELECT).hasAttribute('data-wu-status', 'error');
    assert.dom(SELECT).hasAttribute('aria-invalid', 'true');

    await render(hbs`<Woven::Select @valid={{true}} @options={{array "A"}} />`);
    assert.dom(SELECT).hasAttribute('data-wu-status', 'success');

    await render(hbs`<Woven::Select @status="success" @invalid={{true}} @options={{array "A"}} />`);
    assert.dom(SELECT).hasAttribute('data-wu-status', 'success');
    assert.dom(SELECT).doesNotHaveAttribute('aria-invalid');
  });

  test('...attributes land on the select', async function (assert) {
    await render(hbs`<Woven::Select @options={{array "A"}} class="custom" data-test-x="1" aria-label="Type" />`);

    assert.dom(SELECT).hasClass('wu-select').hasClass('custom').hasAttribute('data-test-x', '1');
    assert.dom(SELECT).hasAttribute('aria-label', 'Type');
  });
});
