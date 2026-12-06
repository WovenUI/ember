import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

function errorId(root) {
  return root.querySelector('.wu-field-message.error')?.id;
}

function hintId(root) {
  return root.querySelector('[data-test-wu-field-hint]')?.id;
}

module('Integration | Component | woven/field status', function (hooks) {
  setupRenderingTest(hooks);

  test('no status leaves the control unmarked', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name"><Woven::Input /></Woven::Field>
    `);

    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('input').doesNotHaveAttribute('data-wu-field-status');
    assert.dom('input').doesNotHaveAttribute('aria-describedby');
    assert
      .dom('[data-test-wu-field]')
      .doesNotHaveClass('reserve-space', 'no message line is reserved without @hint');
    assert.dom('.wu-field-message').doesNotExist();
  });

  test('@status error marks the control invalid and describes it', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Rent" @status="error" @hint="Enter a rent greater than 0">
        <Woven::Input />
      </Woven::Field>
    `);

    const id = errorId(this.element);
    assert.ok(id, 'the error has an id');
    assert.dom('input').hasAttribute('aria-invalid', 'true');
    assert.dom('input').hasAttribute('aria-describedby', id);
    assert
      .dom('[data-test-wu-field-error]')
      .hasText('Enter a rent greater than 0');
    assert
      .dom('[data-test-wu-field-error]')
      .hasClass('wu-field-message', 'the CSS kit message draws the error marker');
    assert.dom('[data-test-wu-field-error]').hasClass('error');
    assert
      .dom('[data-test-wu-field-hint]')
      .doesNotExist('the one message renders as the error');
  });

  test('aria-describedby lists the hint id before a caller id', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Rent" @hint="Whole dirhams">
        <input type="text" aria-describedby="caller-note" />
      </Woven::Field>
    `);

    assert
      .dom('input')
      .hasAttribute('aria-describedby', `${hintId(this.element)} caller-note`);
  });

  test('@required sets aria-required on the control', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name" @required={{true}}><Woven::Input /></Woven::Field>
    `);

    assert.dom('input').hasAttribute('aria-required', 'true');
    const label = this.element.querySelector('.wu-field-label');
    assert.true(
      getComputedStyle(label, '::after').content.includes('*'),
      'the CSS kit draws the required marker from aria-required',
    );
  });

  test('the wiring follows @status, @hint and @required as they change', async function (assert) {
    this.status = null;
    this.required = false;
    await render(hbs`
      <Woven::Field
        @label="Rent"
        @hint="Whole dirhams"
        @status={{this.status}}
        @required={{this.required}}
      >
        <Woven::Input />
      </Woven::Field>
    `);

    const hint = hintId(this.element);
    assert.dom('input').hasAttribute('aria-describedby', hint);
    assert.dom('input').doesNotHaveAttribute('aria-invalid');

    this.set('status', 'error');
    this.set('required', true);
    await settled();
    assert.dom('input').hasAttribute('aria-invalid', 'true');
    assert.dom('input').hasAttribute('aria-describedby', errorId(this.element));
    assert.dom('input').hasAttribute('aria-required', 'true');

    this.set('status', null);
    this.set('required', false);
    await settled();
    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('input').hasAttribute('aria-describedby', hint);
    assert.dom('input').doesNotHaveAttribute('aria-required');
  });

  test('@status warning and success mark the control without aria-invalid', async function (assert) {
    this.status = 'warning';
    await render(hbs`
      <Woven::Field @label="Rent" @hint="Above the area average" @status={{this.status}}>
        <Woven::Input />
      </Woven::Field>
    `);

    assert.dom('input').hasAttribute('data-wu-field-status', 'warning');
    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-wu-field-hint]').hasClass('warning');

    this.set('status', 'success');
    await settled();
    assert.dom('input').hasAttribute('data-wu-field-status', 'success');
    assert.dom('[data-test-wu-field-hint]').hasClass('success');
  });

  test('@invalid aliases error and @valid aliases success', async function (assert) {
    await render(hbs`
      <Woven::Field @label="A" @invalid={{true}}><Woven::Input data-test-a /></Woven::Field>
      <Woven::Field @label="B" @valid={{true}}><Woven::Input data-test-b /></Woven::Field>
    `);

    assert.dom('[data-test-a]').hasAttribute('aria-invalid', 'true');
    assert.dom('[data-test-a]').hasAttribute('data-wu-field-status', 'error');
    assert.dom('[data-test-b]').hasAttribute('data-wu-field-status', 'success');
  });

  test('an explicit control status wins over the field', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Rent" @status="error" @hint="Enter a rent">
        <Woven::Input @status="success" />
      </Woven::Field>
    `);

    assert.dom('input').hasAttribute('data-wu-status', 'success');
    assert.dom('input').doesNotHaveAttribute('aria-invalid');
    assert.dom('input').doesNotHaveAttribute('data-wu-field-status');
  });

  test('status reaches a checkbox, a select and a dropdown trigger', async function (assert) {
    this.options = ['One', 'Two'];
    await render(hbs`
      <Woven::Field @label="Agree" @status="error" @hint="Accept the terms to continue">
        <Woven::Checkbox @label="I agree" />
      </Woven::Field>
      <Woven::Field @label="Kind" @status="error" @hint="Choose a kind">
        <Woven::Select @options={{this.options}} />
      </Woven::Field>
      <Woven::Field @label="Status" @status="error" @hint="Choose a status">
        <Woven::Dropdown @options={{this.options}} />
      </Woven::Field>
    `);

    assert
      .dom('[data-test-wu-checkbox-input]')
      .hasAttribute('aria-invalid', 'true');
    assert.dom('[data-test-wu-select]').hasAttribute('aria-invalid', 'true');
    assert
      .dom('[data-test-wu-dropdown-trigger]')
      .hasAttribute('aria-invalid', 'true');
  });

  test('the reserve-space field keeps the same height with and without a message', async function (assert) {
    this.noHint = undefined;
    await render(hbs`
      <Woven::Field @label="Empty" @hint={{this.noHint}} data-test-empty><Woven::Input /></Woven::Field>
      <Woven::Field @label="Filled" @status="error" @hint="Enter a value" data-test-filled>
        <Woven::Input />
      </Woven::Field>
    `);

    const empty = this.element.querySelector('[data-test-empty]');
    const filled = this.element.querySelector('[data-test-filled]');
    assert.ok(
      parseFloat(getComputedStyle(empty, '::after').blockSize) > 0,
      'the empty field reserves a message line',
    );
    assert.strictEqual(
      empty.getBoundingClientRect().height,
      filled.getBoundingClientRect().height,
      'a one-line message does not change the field height',
    );
  });

  test('a wu-form with reserve-space reserves the line for fields without @hint', async function (assert) {
    this.reserve = true;
    await render(hbs`
      <form class="wu-form {{if this.reserve 'reserve-space'}}">
        <Woven::Field @label="Plain" data-test-plain><Woven::Input /></Woven::Field>
        <Woven::Field @label="Filled" @status="error" @hint="Enter a value" data-test-filled>
          <Woven::Input />
        </Woven::Field>
      </form>
    `);

    const plain = this.element.querySelector('[data-test-plain]');
    const filled = this.element.querySelector('[data-test-filled]');
    assert
      .dom(plain)
      .doesNotHaveClass('reserve-space', 'the form reserves the line, not the field');
    assert.strictEqual(
      plain.getBoundingClientRect().height,
      filled.getBoundingClientRect().height,
      'a field without @hint is as tall as one with an error',
    );

    this.set('reserve', false);
    await settled();
    assert.true(
      plain.getBoundingClientRect().height < filled.getBoundingClientRect().height,
      'a plain wu-form reserves nothing',
    );
  });

  test('the yielded hash carries the status and message ids', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Rent" @status="error" @hint="Enter a rent" as |f|>
        <span data-test-out>{{f.status}} {{f.invalid}} {{f.describedBy}}</span>
      </Woven::Field>
    `);

    assert
      .dom('[data-test-out]')
      .hasText(`error true ${errorId(this.element)}`);
  });
});
