import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const SPINNER = '[data-test-wu-spinner]';

module('Integration | Component | woven/spinner', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a span with the kit spinner class', async function (assert) {
    await render(hbs`<Woven::Spinner />`);

    assert.dom(SPINNER).exists();
    assert.strictEqual(this.element.querySelector(SPINNER).tagName, 'SPAN');
    assert.dom(SPINNER).hasAttribute('class', 'wu-spinner');
  });

  test('announces itself as a loading status', async function (assert) {
    await render(hbs`<Woven::Spinner />`);

    assert.dom(SPINNER).hasAttribute('role', 'status');
    assert.dom(SPINNER).hasAttribute('aria-label', 'Loading');
  });

  test('sizes fold into sm and lg', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Spinner @size={{this.size}} />`);
      assert.dom(SPINNER).hasAttribute('class', `wu-spinner ${modifier}`, `${size} renders ${modifier}`);
    }
  });

  test('md and unknown sizes render the default spinner', async function (assert) {
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Spinner @size={{this.size}} />`);
      assert.dom(SPINNER).hasAttribute('class', 'wu-spinner', `${size} renders the default`);
    }
  });

  test('an aria-label passed in replaces Loading', async function (assert) {
    await render(hbs`<Woven::Spinner aria-label="Saving" />`);

    assert.dom(SPINNER).hasAttribute('aria-label', 'Saving');
  });

  test('...attributes land on the span', async function (assert) {
    await render(hbs`<Woven::Spinner class="extra" data-test-x />`);

    assert.dom(SPINNER).hasClass('extra');
    assert.dom(SPINNER).hasClass('wu-spinner');
    assert.dom(SPINNER).hasAttribute('data-test-x');
  });
});
