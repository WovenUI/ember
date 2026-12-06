import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TOGGLE = '[data-test-wu-toggle]';
const INPUT = '[data-test-wu-toggle-input]';

module('Integration | Component | woven/toggle', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a label holding a switch checkbox', async function (assert) {
    await render(hbs`<Woven::Toggle aria-label="On" />`);

    assert.strictEqual(this.element.querySelector(TOGGLE).tagName, 'LABEL');
    assert.dom(TOGGLE).hasAttribute('class', 'wu-toggle');
    assert.dom(`${TOGGLE} ${INPUT}`).hasAttribute('type', 'checkbox');
    assert.dom(INPUT).hasAttribute('role', 'switch');
    assert.dom(INPUT).hasClass('wu-toggle-input');
  });

  test('no aria-checked: the native checked state carries it', async function (assert) {
    await render(hbs`<Woven::Toggle @checked={{true}} />`);

    assert.dom(INPUT).doesNotHaveAttribute('aria-checked');
  });

  test('sizes fold into sm and lg on the label', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Toggle @size={{this.size}} />`);
      assert.dom(TOGGLE).hasAttribute('class', `wu-toggle ${modifier}`, `${size} renders ${modifier}`);
    }
  });

  test('md and unknown sizes render the default toggle', async function (assert) {
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Toggle @size={{this.size}} />`);
      assert.dom(TOGGLE).hasAttribute('class', 'wu-toggle', `${size} renders the default`);
    }
  });

  test('@checked sets the checked state, both ways', async function (assert) {
    this.set('checked', true);
    await render(hbs`<Woven::Toggle @checked={{this.checked}} />`);
    assert.dom(INPUT).isChecked();

    this.set('checked', false);
    assert.dom(INPUT).isNotChecked();
  });

  test('@disabled disables the input, both ways', async function (assert) {
    this.set('disabled', true);
    await render(hbs`<Woven::Toggle @disabled={{this.disabled}} />`);
    assert.dom(INPUT).isDisabled();

    this.set('disabled', false);
    assert.dom(INPUT).isNotDisabled();
  });

  test('clicking calls @onChange with the new checked state and the event', async function (assert) {
    const calls = [];
    this.onChange = (checked, event) => calls.push([checked, event.type]);
    await render(hbs`<Woven::Toggle @onChange={{this.onChange}} />`);

    await click(INPUT);
    await click(INPUT);

    assert.deepEqual(calls, [
      [true, 'change'],
      [false, 'change'],
    ]);
  });

  test('clicking without @onChange does not throw', async function (assert) {
    await render(hbs`<Woven::Toggle />`);

    await click(INPUT);

    assert.dom(INPUT).isChecked();
  });

  test('@status error sets data-wu-status and aria-invalid on the input', async function (assert) {
    await render(hbs`<Woven::Toggle @status="error" />`);

    assert.dom(INPUT).hasAttribute('data-wu-status', 'error');
    assert.dom(INPUT).hasAttribute('aria-invalid', 'true');
  });

  test('@status warning and success set data-wu-status without aria-invalid', async function (assert) {
    for (const status of ['warning', 'success']) {
      this.set('status', status);
      await render(hbs`<Woven::Toggle @status={{this.status}} />`);
      assert.dom(INPUT).hasAttribute('data-wu-status', status);
      assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
    }
  });

  test('no status attributes by default or for an unknown status', async function (assert) {
    await render(hbs`<Woven::Toggle />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');

    await render(hbs`<Woven::Toggle @status="nonsense" />`);
    assert.dom(INPUT).doesNotHaveAttribute('data-wu-status');
  });

  test('@invalid aliases error and @valid aliases success', async function (assert) {
    await render(hbs`<Woven::Toggle @invalid={{true}} />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'error');
    assert.dom(INPUT).hasAttribute('aria-invalid', 'true');

    await render(hbs`<Woven::Toggle @valid={{true}} />`);
    assert.dom(INPUT).hasAttribute('data-wu-status', 'success');
    assert.dom(INPUT).doesNotHaveAttribute('aria-invalid');
  });

  test('@describedBy reaches aria-describedby', async function (assert) {
    await render(hbs`<Woven::Toggle @describedBy="hint-1" />`);
    assert.dom(INPUT).hasAttribute('aria-describedby', 'hint-1');

    await render(hbs`<Woven::Toggle />`);
    assert.dom(INPUT).doesNotHaveAttribute('aria-describedby');
  });

  test('@required sets aria-required, both ways', async function (assert) {
    await render(hbs`<Woven::Toggle @required={{true}} />`);
    assert.dom(INPUT).hasAttribute('aria-required', 'true');

    await render(hbs`<Woven::Toggle @required={{false}} />`);
    assert.dom(INPUT).doesNotHaveAttribute('aria-required');
  });

  test('the default block renders the kit label part, absent without it', async function (assert) {
    await render(hbs`<Woven::Toggle>Autopay</Woven::Toggle>`);
    assert.dom(`${TOGGLE} .wu-toggle-label`).hasText('Autopay');

    await render(hbs`<Woven::Toggle aria-label="On" />`);
    assert.dom('.wu-toggle-label').doesNotExist();
  });

  test('clicking the label text toggles the switch', async function (assert) {
    const calls = [];
    this.onChange = (checked) => calls.push(checked);
    await render(hbs`<Woven::Toggle @onChange={{this.onChange}}>Autopay</Woven::Toggle>`);

    await click('.wu-toggle-label');

    assert.deepEqual(calls, [true]);
  });

  test('...attributes land on the label, not the input', async function (assert) {
    await render(hbs`<Woven::Toggle class="extra" data-test-x />`);

    assert.dom(TOGGLE).hasClass('extra');
    assert.dom(TOGGLE).hasClass('wu-toggle');
    assert.dom(TOGGLE).hasAttribute('data-test-x');
    assert.dom(INPUT).doesNotHaveAttribute('data-test-x');
  });

  test('aria-label and aria-labelledby move from the label to the input', async function (assert) {
    await render(hbs`<Woven::Toggle aria-label="Autopay" aria-labelledby="autopay-label" />`);

    assert.dom(INPUT).hasAttribute('aria-label', 'Autopay');
    assert.dom(INPUT).hasAttribute('aria-labelledby', 'autopay-label');
    assert.dom(TOGGLE).doesNotHaveAttribute('aria-label');
    assert.dom(TOGGLE).doesNotHaveAttribute('aria-labelledby');
  });
});
