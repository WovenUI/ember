import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const DOT = '[data-test-wu-dot]';

module('Integration | Component | woven/dot', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders an empty kit dot by default', async function (assert) {
    await render(hbs`<Woven::Dot />`);

    assert.strictEqual(document.querySelector(DOT).tagName, 'SPAN');
    assert.dom(DOT).hasAttribute('class', 'wu-dot');
    assert.dom(DOT).hasText('');
  });

  test('each kit variant adds its modifier', async function (assert) {
    for (const variant of ['brand', 'success', 'warning', 'danger', 'info']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Dot @variant={{this.variant}} />`);
      assert.dom(DOT).hasAttribute('class', `wu-dot ${variant}`, `${variant} renders its modifier`);
    }
  });

  test('secondary and unknown variants render the default dot', async function (assert) {
    for (const variant of ['secondary', 'primary', 'nope']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Dot @variant={{this.variant}} />`);
      assert.dom(DOT).hasAttribute('class', 'wu-dot', `${variant} renders the default`);
    }
  });

  test('@pulse adds animated both ways', async function (assert) {
    this.set('pulse', true);
    await render(hbs`<Woven::Dot @variant="success" @pulse={{this.pulse}} />`);
    assert.dom(DOT).hasAttribute('class', 'wu-dot success animated');

    this.set('pulse', false);
    assert.dom(DOT).hasAttribute('class', 'wu-dot success');
  });

  test('attributes land on the dot', async function (assert) {
    await render(hbs`<Woven::Dot class="extra" aria-hidden="true" data-test-x />`);

    assert.dom(DOT).hasClass('wu-dot');
    assert.dom(DOT).hasClass('extra');
    assert.dom(DOT).hasAttribute('data-test-x');
    assert.dom(DOT).hasAttribute('aria-hidden', 'true');
  });
});
