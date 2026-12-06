import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

module('Integration | Component | woven/field', function (hooks) {
  setupRenderingTest(hooks);

  test('the label points at the yielded native control', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Bank Name">
        <input type="text" />
      </Woven::Field>
    `);

    const label = this.element.querySelector('.wu-field-label');
    const input = this.element.querySelector('input');

    assert.ok(input.id, 'the control gets an id');
    assert.strictEqual(
      label.getAttribute('for'),
      input.id,
      'the label points at that id',
    );
  });

  test('@hint passed as undefined adds the kit reserve-space class', async function (assert) {
    this.hint = undefined;
    await render(hbs`
      <Woven::Field @label="Name" @hint={{this.hint}}><Woven::Input /></Woven::Field>
    `);

    assert.dom('[data-test-wu-field]').hasClass('reserve-space');
    assert.dom('.wu-field-message').doesNotExist('an empty hint renders no message');
  });

  test('@hint passed with a message adds the kit reserve-space class', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name" @hint="Enter a name"><Woven::Input /></Woven::Field>
    `);

    assert.dom('[data-test-wu-field]').hasClass('reserve-space');
  });

  test('without @hint the kit reserve-space class is omitted', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name"><Woven::Input /></Woven::Field>
    `);

    assert.dom('[data-test-wu-field]').hasClass('wu-field');
    assert.dom('[data-test-wu-field]').doesNotHaveClass('reserve-space');
  });

  test('an id the caller already set is kept', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Amount">
        <input type="text" id="my-own-id" />
      </Woven::Field>
    `);

    assert.dom('input').hasAttribute('id', 'my-own-id');
    assert
      .dom('.wu-field-label')
      .hasAttribute('for', 'my-own-id', 'the label follows the caller id');
  });

  test('a non-native control is labelled by reference', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Property">
        <button type="button" role="combobox">Select a property...</button>
      </Woven::Field>
    `);

    const label = this.element.querySelector('.wu-field-label');
    assert.dom('button').hasAttribute('aria-labelledby', label.id);
    assert
      .dom('.wu-field-label')
      .doesNotHaveAttribute('for', 'no dangling for on a non-native control');
  });

  test('a control that already carries its own label is left alone', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Property">
        <button type="button" role="combobox" aria-label="Pick one">x</button>
      </Woven::Field>
    `);

    assert.dom('button').hasAttribute('aria-label', 'Pick one');
    assert.dom('button').doesNotHaveAttribute('aria-labelledby');
  });

  test('a help button never stands in for the control', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Property" @tooltip="Pick the property this belongs to.">
        <button type="button" role="combobox">Select a property...</button>
      </Woven::Field>
    `);

    const label = this.element.querySelector('.wu-field-label');
    const control = this.element.querySelector('[role="combobox"]');
    const info = this.element.querySelector('[data-test-wu-field-help]');
    const popover = this.element.querySelector(
      '[data-test-wu-field-help-popover]',
    );

    assert.dom(control).hasAttribute('aria-labelledby', label.id);
    assert
      .dom(info)
      .doesNotHaveAttribute('aria-labelledby', 'the help button keeps its own name');
    assert
      .dom(info)
      .hasAttribute('aria-label', 'More information about Property');
    assert.dom(info).hasAttribute('popovertarget', popover.id);
    assert.dom(popover).hasAttribute('popover');
    assert.dom(popover).hasText('Pick the property this belongs to.');
  });

  test('a field with no label renders and wires nothing', async function (assert) {
    await render(hbs`
      <Woven::Field>
        <input type="text" />
      </Woven::Field>
    `);

    assert.dom('[data-test-wu-field]').exists();
    assert.dom('.wu-field-label').doesNotExist();
    assert.dom('input').doesNotHaveAttribute('id');
  });

  test('@placeholder without @label floats as the label', async function (assert) {
    await render(hbs`
      <Woven::Field @placeholder="Property name"><input type="text" /></Woven::Field>
    `);

    assert.dom('[data-test-wu-field]').hasClass('floating');
    assert.dom('.wu-field-label').hasText('Property name');
    assert.dom('input').hasAttribute('placeholder', ' ');
  });

  test('@hint describes the control and @status error turns it into the error', async function (assert) {
    this.status = null;
    this.hint = 'We never share it.';
    await render(hbs`
      <Woven::Field @label="Email" @hint={{this.hint}} @status={{this.status}}>
        <input type="email" />
      </Woven::Field>
    `);

    const hint = this.element.querySelector('[data-test-wu-field-hint]');
    assert.dom(hint).hasText('We never share it.');
    assert.dom('input').hasAttribute('aria-describedby', hint.id);
    assert.dom('input').doesNotHaveAttribute('aria-invalid');

    this.set('status', 'error');
    this.set('hint', 'Enter a valid email');
    await settled();

    const error = this.element.querySelector('[data-test-wu-field-error]');
    assert.dom(error).hasText('Enter a valid email');
    assert.dom('[data-test-wu-field-hint]').doesNotExist();
    assert.dom('input').hasAttribute('aria-describedby', error.id);
    assert.dom('input').hasAttribute('aria-invalid', 'true');
    assert.dom('input').hasAttribute('data-wu-field-status', 'error');
    assert.true(
      getComputedStyle(error).display !== 'none',
      'the kit shows the error message once the control is aria-invalid',
    );
  });

  test('@status warning and success tone the message without aria-invalid', async function (assert) {
    this.status = 'warning';
    await render(hbs`
      <Woven::Field @label="Rent" @status={{this.status}} @hint="Check the amount">
        <input type="text" />
      </Woven::Field>
    `);

    assert.dom('input').hasAttribute('data-wu-field-status', 'warning');
    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-wu-field-hint]').hasAttribute('class', 'wu-field-message warning');

    this.set('status', 'success');
    await settled();
    assert.dom('input').hasAttribute('data-wu-field-status', 'success');
    assert.dom('[data-test-wu-field-hint]').hasAttribute('class', 'wu-field-message success');
  });

  test('@invalid tones the message as an error', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Rent" @invalid={{true}} @hint="Enter a rent"><input type="text" /></Woven::Field>
    `);

    assert.dom('[data-test-wu-field-error]').hasAttribute('class', 'wu-field-message error');
    assert.dom('input').hasAttribute('aria-invalid', 'true');
  });

  test('@invalid and @valid alias error and success', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Bad" @invalid={{true}}><input type="text" class="bad" /></Woven::Field>
      <Woven::Field @label="Good" @valid={{true}}><input type="text" class="good" /></Woven::Field>
    `);

    assert.dom('.bad').hasAttribute('aria-invalid', 'true');
    assert.dom('.bad').hasAttribute('data-wu-field-status', 'error');
    assert.dom('.good').hasAttribute('data-wu-field-status', 'success');
    assert.dom('.good').doesNotHaveAttribute('aria-invalid');
  });

  test('@required sets aria-required on the control', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name" @required={{true}}><input type="text" /></Woven::Field>
    `);

    assert.dom('input').hasAttribute('aria-required', 'true');
  });

  test('@horizontal adds the kit modifier, ignored in floating mode', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name" @horizontal={{true}} class="static"><input type="text" /></Woven::Field>
      <Woven::Field @placeholder="Name" @horizontal={{true}} class="float"><input type="text" /></Woven::Field>
    `);

    assert.dom('.static').hasClass('horizontal');
    assert.dom('.float').hasClass('floating').doesNotHaveClass('horizontal');
  });
});
