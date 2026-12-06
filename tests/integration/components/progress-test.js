import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const BAR = '[data-test-wu-progress]';
const LABEL = '[data-test-wu-progress-label]';

module('Integration | Component | woven/progress', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a native progress with max 100', async function (assert) {
    await render(hbs`<Woven::Progress @value={{35}} />`);

    assert.dom(`progress${BAR}`).hasAttribute('class', 'wu-progress');
    assert.dom(BAR).hasAttribute('max', '100');
    assert.dom(BAR).hasAttribute('value', '35');
  });

  test('a missing value renders 0', async function (assert) {
    await render(hbs`<Woven::Progress />`);

    assert.dom(BAR).hasAttribute('value', '0');
  });

  test('the value is clamped to 0 through 100', async function (assert) {
    const cases = [
      [150, '100'],
      [-5, '0'],
      [100, '100'],
      [0, '0'],
    ];
    for (const [input, expected] of cases) {
      this.set('value', input);
      await render(hbs`<Woven::Progress @value={{this.value}} />`);
      assert.dom(BAR).hasAttribute('value', expected, `${input} renders ${expected}`);
    }
  });

  test('numeric strings are read as numbers and other input renders 0', async function (assert) {
    await render(hbs`<Woven::Progress @value="42" />`);
    assert.dom(BAR).hasAttribute('value', '42');

    await render(hbs`<Woven::Progress @value="abc" />`);
    assert.dom(BAR).hasAttribute('value', '0');
  });

  test('@indeterminate omits the value attribute', async function (assert) {
    await render(hbs`<Woven::Progress @indeterminate={{true}} @value={{50}} />`);

    assert.dom(BAR).doesNotHaveAttribute('value');
    assert.dom(BAR).hasAttribute('max', '100');
    assert.strictEqual(document.querySelector(BAR).position, -1, 'the native bar is indeterminate');
  });

  test('@indeterminate false keeps the value', async function (assert) {
    await render(hbs`<Woven::Progress @indeterminate={{false}} @value={{50}} />`);

    assert.dom(BAR).hasAttribute('value', '50');
  });

  test('role variants add their kit modifier', async function (assert) {
    for (const variant of ['success', 'danger', 'warning', 'info']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Progress @variant={{this.variant}} @value={{10}} />`);
      assert.dom(BAR).hasAttribute('class', `wu-progress ${variant}`, `${variant} renders its modifier`);
    }
  });

  test('brand, secondary and unknown variants render the default fill', async function (assert) {
    for (const variant of ['brand', 'secondary', 'primary']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Progress @variant={{this.variant}} @value={{10}} />`);
      assert.dom(BAR).hasAttribute('class', 'wu-progress', `${variant} renders the default`);
    }
  });

  test('sizes fold into sm and lg, and md or unknown render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Progress @size={{this.size}} @value={{10}} />`);
      assert.dom(BAR).hasAttribute('class', `wu-progress ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Progress @size={{this.size}} @value={{10}} />`);
      assert.dom(BAR).hasAttribute('class', 'wu-progress', `${size} renders the default`);
    }
  });

  test('variant and size combine', async function (assert) {
    await render(hbs`<Woven::Progress @variant="danger" @size="lg" @value={{10}} />`);

    assert.dom(BAR).hasAttribute('class', 'wu-progress danger lg');
  });

  test('no label renders without @showText', async function (assert) {
    await render(hbs`<Woven::Progress @value={{10}} @label="Ignored" />`);

    assert.dom(LABEL).doesNotExist();
  });

  test('@showText renders the clamped value as a label linked to the bar', async function (assert) {
    await render(hbs`<Woven::Progress @value={{120}} @showText={{true}} />`);

    assert.dom(`label${LABEL}`).hasClass('wu-progress-label');
    assert.dom(LABEL).hasText('100%');
    const bar = document.querySelector(BAR);
    assert.ok(bar.id, 'the bar has an id');
    assert.dom(LABEL).hasAttribute('for', bar.id);
    assert.strictEqual(bar.labels[0], document.querySelector(LABEL), 'the label names the bar');
  });

  test('@label replaces the percent text', async function (assert) {
    await render(hbs`<Woven::Progress @value={{35}} @showText={{true}} @label="7 of 20 units" />`);

    assert.dom(LABEL).hasText('7 of 20 units');
  });

  test('an indeterminate bar keeps its label link', async function (assert) {
    await render(hbs`<Woven::Progress @indeterminate={{true}} @showText={{true}} @label="Loading" />`);

    assert.dom(LABEL).hasAttribute('for', document.querySelector(BAR).id);
  });

  test('each instance gets its own id', async function (assert) {
    await render(hbs`
      <Woven::Progress @value={{1}} @showText={{true}} />
      <Woven::Progress @value={{2}} @showText={{true}} />
    `);

    const [a, b] = document.querySelectorAll(BAR);
    assert.notStrictEqual(a.id, b.id);
  });

  test('...attributes land on the progress, not the label', async function (assert) {
    await render(hbs`
      <Woven::Progress @value={{10}} @showText={{true}} class="custom" data-test-x="1" aria-label="Upload" />
    `);

    assert.dom(BAR).hasClass('wu-progress').hasClass('custom').hasAttribute('data-test-x', '1');
    assert.dom(BAR).hasAttribute('aria-label', 'Upload');
    assert.dom(LABEL).doesNotHaveClass('custom');
    assert.dom(LABEL).doesNotHaveAttribute('data-test-x');
  });

  test('...attributes also land on an indeterminate progress', async function (assert) {
    await render(hbs`<Woven::Progress @indeterminate={{true}} class="custom" data-test-x="1" />`);

    assert.dom(BAR).hasClass('custom').hasAttribute('data-test-x', '1');
  });
});
