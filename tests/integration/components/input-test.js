import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, fillIn, click } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

module('Integration | Component | woven/input', function (hooks) {
  setupRenderingTest(hooks);

  test('@inputmode reaches the input', async function (assert) {
    await render(hbs`<Woven::Input @inputmode="numeric" />`);

    assert.dom('input').hasAttribute('inputmode', 'numeric');
    assert.dom('input').hasAttribute('type', 'text');
  });

  test('no inputmode attribute without @inputmode', async function (assert) {
    await render(hbs`<Woven::Input />`);

    assert.dom('input').doesNotHaveAttribute('inputmode');
  });

  test('@status sets data-wu-status, and aria-invalid only for errors', async function (assert) {
    await render(hbs`
      <Woven::Input @status="error" data-test-error />
      <Woven::Input @status="warning" data-test-warning />
      <Woven::Input @invalid={{true}} data-test-invalid />
      <Woven::Input @status="nonsense" data-test-unknown />
    `);

    assert.dom('[data-test-error]').hasAttribute('data-wu-status', 'error');
    assert.dom('[data-test-error]').hasAttribute('aria-invalid', 'true');
    assert.dom('[data-test-warning]').hasAttribute('data-wu-status', 'warning');
    assert.dom('[data-test-warning]').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-invalid]').hasAttribute('aria-invalid', 'true');
    assert.dom('[data-test-unknown]').hasClass('wu-input');
    assert.dom('[data-test-unknown]').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-unknown]').doesNotHaveAttribute('data-wu-status');
  });

  test('@onInput receives each value', async function (assert) {
    const seen = [];
    this.onInput = (value) => seen.push(value);
    await render(hbs`<Woven::Input @onInput={{this.onInput}} />`);

    await fillIn('input', '123');

    assert.deepEqual(seen, ['123']);
  });

  test('a plain input renders bare, affixes wrap it in wu-input-affix', async function (assert) {
    await render(hbs`<Woven::Input @size="xs" data-test-plain />`);
    assert.dom('[data-test-plain]').hasClass('wu-input');
    assert.dom('[data-test-plain]').hasClass('sm', 'xs folds into sm');
    assert.dom('[data-test-wu-input-affix]').doesNotExist();

    await render(
      hbs`<Woven::Input @size="lg" @prefixIcon="⌕" @clearable={{true}} @value="Bay" data-test-affixed />`,
    );
    assert.dom('[data-test-wu-input-affix]').hasClass('wu-input-affix');
    assert.dom('[data-test-wu-input-affix]').hasClass('lg', 'the size moves to the wrapper');
    assert.dom('[data-test-affixed]').doesNotHaveClass('lg');
    assert.dom('.wu-input-prefix').hasText('⌕');
    assert.dom('[data-test-wu-input-clear]').hasClass('wu-input-clear');
  });

  // input-control: the one input element, bare or inside the affix wrapper.
  test('input-control: a bare input carries the defaults', async function (assert) {
    await render(hbs`<Woven::Input />`);

    assert.dom('input').exists({ count: 1 });
    assert.dom('input').hasAttribute('data-test-wu-input');
    assert.dom('input').hasAttribute('type', 'text');
    assert.dom('input').hasAttribute('class', 'wu-input');
    assert.dom('input').hasAttribute('autocomplete', 'off');
    assert.dom('input').doesNotHaveAttribute('dir');
    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('input').doesNotHaveAttribute('data-wu-status');
    assert.dom('input').doesNotHaveAttribute('placeholder');
    assert.dom('input').doesNotHaveAttribute('maxlength');
    assert.dom('input').isNotDisabled();
    assert.dom('input').doesNotHaveAttribute('readonly');
  });

  test('input-control: tel, number, email and url are pinned to ltr', async function (assert) {
    for (const type of ['tel', 'number', 'email', 'url']) {
      this.set('type', type);
      await render(hbs`<Woven::Input @type={{this.type}} />`);
      assert.dom('input').hasAttribute('type', type);
      assert.dom('input').hasAttribute('dir', 'ltr', `${type} reads ltr`);
    }
  });

  test('input-control: other types carry no dir', async function (assert) {
    for (const type of ['text', 'search', 'password']) {
      this.set('type', type);
      await render(hbs`<Woven::Input @type={{this.type}} />`);
      assert.dom('input').doesNotHaveAttribute('dir', `${type} has no dir`);
    }
  });

  test('input-control: native arguments reach the bare input', async function (assert) {
    await render(hbs`
      <Woven::Input
        @value="Bay"
        @placeholder="Name"
        @maxlength={{20}}
        @autocomplete="name"
        @disabled={{true}}
        @readonly={{true}}
      />
    `);

    assert.dom('input').hasValue('Bay');
    assert.dom('input').hasAttribute('placeholder', 'Name');
    assert.dom('input').hasAttribute('maxlength', '20');
    assert.dom('input').hasAttribute('autocomplete', 'name');
    assert.dom('input').isDisabled();
    assert.dom('input').hasAttribute('readonly');
  });

  test('input-control: inside the affix wrapper the input keeps every argument and state', async function (assert) {
    await render(hbs`
      <Woven::Input
        @type="email"
        @value="a@b.c"
        @placeholder="Email"
        @maxlength={{40}}
        @inputmode="email"
        @status="error"
        @size="sm"
        @prefixIcon="@"
        data-test-x
        class="extra"
      />
    `);

    assert.dom('[data-test-wu-input-affix] > input').exists({ count: 1 });
    assert.dom('input').hasAttribute('class', 'wu-input extra', 'no size on the inner input');
    assert.dom('input').hasValue('a@b.c');
    assert.dom('input').hasAttribute('placeholder', 'Email');
    assert.dom('input').hasAttribute('maxlength', '40');
    assert.dom('input').hasAttribute('inputmode', 'email');
    assert.dom('input').hasAttribute('dir', 'ltr');
    assert.dom('input').hasAttribute('autocomplete', 'off');
    assert.dom('input').hasAttribute('aria-invalid', 'true');
    assert.dom('input').hasAttribute('data-wu-status', 'error');
    assert.dom('input').hasAttribute('data-test-x');
    assert.dom('[data-test-wu-input-affix]').doesNotHaveAttribute('data-test-x');
    assert.dom('[data-test-wu-input-affix]').doesNotHaveClass('extra');
  });

  test('input-control: @onInput and @onChange get the value and event in both layouts', async function (assert) {
    const calls = [];
    this.onInput = (value, event) => calls.push(['input', value, event.type]);
    this.onChange = (value, event) => calls.push(['change', value, event.type]);

    await render(hbs`<Woven::Input @onInput={{this.onInput}} @onChange={{this.onChange}} />`);
    await fillIn('input', 'one');

    await render(
      hbs`<Woven::Input @suffixIcon="%" @onInput={{this.onInput}} @onChange={{this.onChange}} />`,
    );
    await fillIn('input', 'two');

    assert.deepEqual(calls, [
      ['input', 'one', 'input'],
      ['change', 'one', 'change'],
      ['input', 'two', 'input'],
      ['change', 'two', 'change'],
    ]);
  });

  test('input-control: the prefix and suffix render hidden around the input', async function (assert) {
    await render(hbs`<Woven::Input @prefixIcon="⌕" @suffixIcon="%" />`);

    const wrapper = this.element.querySelector('[data-test-wu-input-affix]');
    const parts = Array.from(wrapper.children).map((child) => child.className);
    assert.deepEqual(parts, ['wu-input-prefix', 'wu-input', 'wu-input-suffix']);
    assert.dom('.wu-input-prefix').hasAttribute('aria-hidden', 'true');
    assert.dom('.wu-input-suffix').hasAttribute('aria-hidden', 'true');
    assert.dom('.wu-input-suffix').hasText('%');
  });

  test('input-control: the clear button shows only with a value', async function (assert) {
    this.set('value', '');
    await render(hbs`<Woven::Input @clearable={{true}} @value={{this.value}} />`);
    assert.dom('[data-test-wu-input-affix]').exists('clearable alone wraps the input');
    assert.dom('[data-test-wu-input-clear]').doesNotExist();

    this.set('value', 'Bay');
    assert.dom('[data-test-wu-input-clear]').hasAttribute('type', 'button');
    assert.dom('[data-test-wu-input-clear]').hasAttribute('aria-label', 'Clear input');

    this.set('value', 0);
    assert.dom('[data-test-wu-input-clear]').exists('zero is a value');
  });

  test('input-control: a disabled or read only input hides the clear button', async function (assert) {
    await render(hbs`<Woven::Input @clearable={{true}} @value="Bay" @disabled={{true}} />`);
    assert.dom('[data-test-wu-input-clear]').doesNotExist();

    await render(hbs`<Woven::Input @clearable={{true}} @value="Bay" @readonly={{true}} />`);
    assert.dom('[data-test-wu-input-clear]').doesNotExist();
  });

  test('input-control: the clear button replaces the suffix while it shows', async function (assert) {
    this.set('value', 'Bay');
    await render(hbs`<Woven::Input @clearable={{true}} @suffixIcon="%" @value={{this.value}} />`);
    assert.dom('[data-test-wu-input-clear]').exists();
    assert.dom('.wu-input-suffix').doesNotExist();

    this.set('value', '');
    assert.dom('[data-test-wu-input-clear]').doesNotExist();
    assert.dom('.wu-input-suffix').hasText('%');
  });

  test('input-control: clear calls @onInput with an empty string and no event, then @onClear', async function (assert) {
    const calls = [];
    this.onInput = (...args) => calls.push(['input', ...args]);
    this.onClear = (...args) => calls.push(['clear', ...args]);
    await render(
      hbs`<Woven::Input @clearable={{true}} @value="Bay" @onInput={{this.onInput}} @onClear={{this.onClear}} />`,
    );

    await click('[data-test-wu-input-clear]');

    assert.deepEqual(calls, [['input', ''], ['clear']]);
  });

  test('input-control: clearing moves focus to the input', async function (assert) {
    this.value = 'Bay';
    this.onInput = (value) => this.set('value', value);
    await render(
      hbs`<Woven::Input @clearable={{true}} @value={{this.value}} @onInput={{this.onInput}} />`,
    );

    await click('[data-test-wu-input-clear]');

    assert.dom('[data-test-wu-input-clear]').doesNotExist('the button is gone with the value');
    assert.strictEqual(document.activeElement, this.element.querySelector('input'), 'focus is on the input');
  });

  test('input-control: clear without callbacks does not throw', async function (assert) {
    await render(hbs`<Woven::Input @clearable={{true}} @value="Bay" />`);

    await click('[data-test-wu-input-clear]');

    assert.dom('input').exists();
  });

  test('@valid sets the success status and @invalid wins over it', async function (assert) {
    await render(hbs`
      <Woven::Input @valid={{true}} data-test-valid />
      <Woven::Input @valid={{true}} @invalid={{true}} data-test-both />
    `);

    assert.dom('[data-test-valid]').hasAttribute('data-wu-status', 'success');
    assert.dom('[data-test-valid]').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-both]').hasAttribute('data-wu-status', 'error');
    assert.dom('[data-test-both]').hasAttribute('aria-invalid', 'true');
  });
});
