import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const RING = '[data-test-wu-progress-circle]';
const LABEL = '[data-test-wu-progress-circle-label]';

function ringValue() {
  return document
    .querySelector(RING)
    .style.getPropertyValue('--wu-progress-circle--Value')
    .trim();
}

module('Integration | Component | woven/progress-circle', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a progressbar with its range', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @value={{75}} />`);

    assert.dom(RING).hasAttribute('class', 'wu-progress-circle');
    assert.dom(RING).hasAttribute('role', 'progressbar');
    assert.dom(RING).hasAttribute('aria-valuenow', '75');
    assert.dom(RING).hasAttribute('aria-valuemin', '0');
    assert.dom(RING).hasAttribute('aria-valuemax', '100');
  });

  test('the value is written to the kit custom property', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @value={{42}} />`);

    assert.strictEqual(ringValue(), '42');
  });

  test('a missing value renders 0', async function (assert) {
    await render(hbs`<Woven::ProgressCircle />`);

    assert.dom(RING).hasAttribute('aria-valuenow', '0');
    assert.strictEqual(ringValue(), '0');
  });

  test('the value is clamped to 0 through 100', async function (assert) {
    const cases = [
      [140, '100'],
      [-20, '0'],
    ];
    for (const [input, expected] of cases) {
      this.set('value', input);
      await render(hbs`<Woven::ProgressCircle @value={{this.value}} />`);
      assert.dom(RING).hasAttribute('aria-valuenow', expected, `${input} renders ${expected}`);
      assert.strictEqual(ringValue(), expected);
    }
  });

  test('numeric strings are read as numbers and other input renders 0', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @value="64" />`);
    assert.dom(RING).hasAttribute('aria-valuenow', '64');

    await render(hbs`<Woven::ProgressCircle @value="lots" />`);
    assert.dom(RING).hasAttribute('aria-valuenow', '0');
  });

  test('role variants add their kit modifier', async function (assert) {
    for (const variant of ['success', 'danger', 'warning', 'info']) {
      this.set('variant', variant);
      await render(hbs`<Woven::ProgressCircle @variant={{this.variant}} @value={{10}} />`);
      assert.dom(RING).hasAttribute('class', `wu-progress-circle ${variant}`, `${variant} renders its modifier`);
    }
  });

  test('brand, secondary and unknown variants render the default ring', async function (assert) {
    for (const variant of ['brand', 'secondary', 'primary']) {
      this.set('variant', variant);
      await render(hbs`<Woven::ProgressCircle @variant={{this.variant}} @value={{10}} />`);
      assert.dom(RING).hasAttribute('class', 'wu-progress-circle', `${variant} renders the default`);
    }
  });

  test('sizes fold into sm and lg, and md or unknown render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::ProgressCircle @size={{this.size}} @value={{10}} />`);
      assert.dom(RING).hasAttribute('class', `wu-progress-circle ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::ProgressCircle @size={{this.size}} @value={{10}} />`);
      assert.dom(RING).hasAttribute('class', 'wu-progress-circle', `${size} renders the default`);
    }
  });

  test('variant and size combine', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @variant="success" @size="sm" @value={{10}} />`);

    assert.dom(RING).hasAttribute('class', 'wu-progress-circle success sm');
  });

  test('@showText renders the clamped value at the center', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @value={{130}} @showText={{true}} />`);

    assert.dom(`${RING} > ${LABEL}`).hasClass('wu-progress-circle-label');
    assert.dom(LABEL).hasText('100%');
  });

  test('no label renders without @showText', async function (assert) {
    await render(hbs`<Woven::ProgressCircle @value={{30}} />`);
    assert.dom(LABEL).doesNotExist();

    await render(hbs`<Woven::ProgressCircle @value={{30}} @showText={{false}} />`);
    assert.dom(LABEL).doesNotExist();
  });

  test('...attributes land on the ring', async function (assert) {
    await render(hbs`
      <Woven::ProgressCircle @value={{10}} class="custom" data-test-x="1" aria-label="Occupancy" />
    `);

    assert.dom(RING).hasClass('wu-progress-circle').hasClass('custom').hasAttribute('data-test-x', '1');
    assert.dom(RING).hasAttribute('aria-label', 'Occupancy');
  });
});
