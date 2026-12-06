import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

module('Integration | Component | woven/field-group', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a fieldset with a legend and marks the radio set required', async function (assert) {
    await render(hbs`
      <Woven::FieldGroup @label="Payment method" @required={{true}}>
        <Woven::Radio @name="pay" @value="cash" @label="Cash" />
        <Woven::Radio @name="pay" @value="cheque" @label="Cheque" />
      </Woven::FieldGroup>
    `);

    assert.dom('[data-test-wu-field-group]').hasTagName('fieldset');
    assert.dom('[data-test-wu-field-group-legend]').hasTagName('legend');
    assert
      .dom('[data-test-wu-field-group-legend]')
      .includesText('Payment method');
    this.element
      .querySelectorAll('[data-test-wu-radio-input]')
      .forEach((radio) => {
        assert.dom(radio).hasAttribute('required');
        assert.dom(radio).doesNotHaveAttribute('aria-required');
      });
    const marker = getComputedStyle(
      this.element.querySelector('[data-test-wu-field-group-legend]'),
      '::after',
    ).content;
    assert.ok(marker.includes('*'), 'the kit draws one legend marker');
  });

  test('status reaches every child control', async function (assert) {
    this.status = 'error';
    this.hint = 'Choose a payment method';
    await render(hbs`
      <Woven::FieldGroup @label="Payment method" @status={{this.status}} @hint={{this.hint}}>
        <Woven::Radio @name="pay" @value="cash" @label="Cash" />
        <Woven::Radio @name="pay" @value="cheque" @label="Cheque" />
      </Woven::FieldGroup>
    `);

    const radios = this.element.querySelectorAll('[data-test-wu-radio-input]');
    assert.strictEqual(radios.length, 2);
    radios.forEach((radio) => {
      assert.dom(radio).hasAttribute('aria-invalid', 'true');
    });
    const errorId = this.element.querySelector('.wu-field-message.error').id;
    assert
      .dom('[data-test-wu-field-group]')
      .hasAttribute('aria-describedby', errorId);

    this.set('status', null);
    this.set('hint', null);
    await settled();
    radios.forEach((radio) => {
      assert.dom(radio).doesNotHaveAttribute('aria-invalid');
    });
    assert
      .dom('[data-test-wu-field-group]')
      .doesNotHaveAttribute('aria-describedby');
  });

  test('@status warning marks every checkbox', async function (assert) {
    await render(hbs`
      <Woven::FieldGroup @label="Amenities" @status="warning" @hint="Pick at least one">
        <Woven::Checkbox @label="Pool" />
        <Woven::Checkbox @label="Gym" />
      </Woven::FieldGroup>
    `);

    this.element
      .querySelectorAll('[data-test-wu-checkbox-input]')
      .forEach((box) => {
        assert.dom(box).hasAttribute('data-wu-field-status', 'warning');
        assert.dom(box).doesNotHaveAttribute('aria-invalid');
      });
  });

  test('@invalid and @valid alias error and success on every control', async function (assert) {
    await render(hbs`
      <Woven::FieldGroup @label="Bad" @invalid={{true}} class="bad">
        <Woven::Checkbox @label="Pool" />
        <Woven::Checkbox @label="Gym" />
      </Woven::FieldGroup>
      <Woven::FieldGroup @label="Good" @valid={{true}} class="good">
        <Woven::Checkbox @label="Pool" />
      </Woven::FieldGroup>
    `);

    this.element
      .querySelectorAll('.bad [data-test-wu-checkbox-input]')
      .forEach((box) => {
        assert.dom(box).hasAttribute('aria-invalid', 'true');
        assert.dom(box).hasAttribute('data-wu-field-status', 'error');
      });
    assert
      .dom('.good [data-test-wu-checkbox-input]')
      .hasAttribute('data-wu-field-status', 'success');
    assert
      .dom('.good [data-test-wu-checkbox-input]')
      .doesNotHaveAttribute('aria-invalid');
  });

  test('the block yields the status and the message ids', async function (assert) {
    await render(hbs`
      <Woven::FieldGroup @label="Amenities" @status="error" @hint="Pick one" as |group|>
        <span data-test-out data-described={{group.describedBy}}>{{group.status}} {{if group.invalid "invalid"}} {{if group.valid "valid"}}</span>
      </Woven::FieldGroup>
    `);

    assert.dom('[data-test-out]').hasText('error invalid');
    assert
      .dom('[data-test-out]')
      .hasAttribute(
        'data-described',
        this.element
          .querySelector('[data-test-wu-field-group]')
          .getAttribute('aria-describedby'),
      );
  });

  test('a control inside a nested field takes that field\'s required marker, not the group\'s', async function (assert) {
    await render(hbs`
      <Woven::FieldGroup @label="Contact" @required={{true}}>
        <input data-test-direct />
        <Woven::Field @label="Note">
          <input data-test-nested />
        </Woven::Field>
      </Woven::FieldGroup>
    `);

    assert.dom('[data-test-direct]').hasAttribute('aria-required', 'true');
    assert.dom('[data-test-nested]').doesNotHaveAttribute('aria-required');
  });

  test('dropping @required removes the native required it set on radios', async function (assert) {
    this.required = true;
    await render(hbs`
      <Woven::FieldGroup @label="Payment method" @required={{this.required}}>
        <Woven::Radio @name="pay" @value="cash" @label="Cash" />
        <Woven::Radio @name="pay" @value="cheque" @label="Cheque" />
      </Woven::FieldGroup>
    `);
    assert.dom('[data-test-wu-radio-input]').hasAttribute('required');

    this.set('required', false);
    await settled();

    this.element
      .querySelectorAll('[data-test-wu-radio-input]')
      .forEach((radio) => assert.dom(radio).doesNotHaveAttribute('required'));
  });

  test('a control that gains its own status drops the aria-invalid the group wrote', async function (assert) {
    this.setProperties({ groupStatus: 'error', inputStatus: undefined });
    await render(hbs`
      <Woven::FieldGroup @label="Rent" @status={{this.groupStatus}}>
        <Woven::Input @status={{this.inputStatus}} />
      </Woven::FieldGroup>
    `);
    assert.dom('[data-test-wu-input]').hasAttribute('aria-invalid', 'true');
    assert.dom('[data-test-wu-input]').hasAttribute('data-wu-field-status', 'error');

    this.setProperties({ groupStatus: 'success', inputStatus: 'warning' });
    await settled();

    assert.dom('[data-test-wu-input]').hasAttribute('data-wu-status', 'warning');
    assert.dom('[data-test-wu-input]').doesNotHaveAttribute('aria-invalid');
    assert.dom('[data-test-wu-input]').doesNotHaveAttribute('data-wu-field-status');
  });
});
