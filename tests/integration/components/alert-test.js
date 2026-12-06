import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ALERT = '[data-test-wu-alert]';

module('Integration | Component | woven/alert', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the base alert with role alert', async function (assert) {
    await render(hbs`<Woven::Alert @title="Heads up" />`);

    assert.dom(ALERT).hasAttribute('class', 'wu-alert');
    assert.dom(ALERT).hasAttribute('role', 'alert');
  });

  test('each kit variant adds its modifier', async function (assert) {
    for (const variant of ['brand', 'success', 'warning', 'danger', 'info']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Alert @variant={{this.variant}} @title="x" />`);
      assert.dom(ALERT).hasAttribute('class', `wu-alert ${variant}`, `${variant} renders its modifier`);
    }
  });

  test('secondary and unknown variants render the neutral alert', async function (assert) {
    for (const variant of ['secondary', 'primary', 'nope']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Alert @variant={{this.variant}} @title="x" />`);
      assert.dom(ALERT).hasAttribute('class', 'wu-alert', `${variant} renders the default`);
    }
  });

  test('@title and @description render their parts', async function (assert) {
    await render(
      hbs`<Woven::Alert @title="Rent collected" @description="AED 42,000 this week." />`,
    );

    assert.dom('[data-test-wu-alert-title]').hasText('Rent collected');
    assert.dom('[data-test-wu-alert-title]').hasClass('wu-alert-title');
    assert.dom('[data-test-wu-alert-description]').hasText('AED 42,000 this week.');
  });

  test('without @title or @description neither part renders', async function (assert) {
    await render(hbs`<Woven::Alert />`);

    assert.dom('[data-test-wu-alert-title]').doesNotExist();
    assert.dom('[data-test-wu-alert-description]').doesNotExist();
  });

  test('a default block replaces the title and description', async function (assert) {
    await render(hbs`
      <Woven::Alert @title="Ignored" @description="Also ignored">
        <span data-test-custom>Custom body</span>
      </Woven::Alert>
    `);

    assert.dom('[data-test-custom]').hasText('Custom body');
    assert.dom('[data-test-wu-alert-title]').doesNotExist();
    assert.dom('[data-test-wu-alert-description]').doesNotExist();
  });

  test('the actions block renders in the actions row', async function (assert) {
    await render(hbs`
      <Woven::Alert @title="Cheque bounced">
        <:actions><button type="button" data-test-action>Contact</button></:actions>
      </Woven::Alert>
    `);

    assert.dom('[data-test-wu-alert-actions]').hasClass('wu-alert-actions');
    assert.dom('[data-test-wu-alert-actions] [data-test-action]').hasText('Contact');
    assert.dom('[data-test-wu-alert-title]').hasText('Cheque bounced', 'the title still renders beside actions');
  });

  test('no actions row without the actions block', async function (assert) {
    await render(hbs`<Woven::Alert @title="x" />`);

    assert.dom('[data-test-wu-alert-actions]').doesNotExist();
  });

  test('@closable renders the dismiss button as the last child', async function (assert) {
    await render(hbs`<Woven::Alert @title="x" @closable={{true}} />`);

    assert.dom('[data-test-wu-alert-close]').hasClass('wu-alert-close');
    assert.dom('[data-test-wu-alert-close]').hasAttribute('aria-label', 'Dismiss alert');
    assert.dom('[data-test-wu-alert-close]').hasAttribute('type', 'button');
    const alert = document.querySelector(ALERT);
    assert.strictEqual(
      alert.lastElementChild,
      document.querySelector('[data-test-wu-alert-close]'),
    );
  });

  test('no dismiss button without @closable', async function (assert) {
    await render(hbs`<Woven::Alert @title="x" />`);

    assert.dom('[data-test-wu-alert-close]').doesNotExist();
  });

  test('the dismiss button calls @onClose with the click event and does not hide the alert', async function (assert) {
    this.calls = [];
    this.onClose = (...args) => this.calls.push(args);
    await render(
      hbs`<Woven::Alert @title="x" @closable={{true}} @onClose={{this.onClose}} />`,
    );

    await click('[data-test-wu-alert-close]');

    assert.strictEqual(this.calls.length, 1, 'called once');
    assert.strictEqual(this.calls[0].length, 1, 'with one argument');
    assert.true(this.calls[0][0] instanceof Event, 'the argument is the event');
    assert.strictEqual(this.calls[0][0].type, 'click');
    assert.dom(ALERT).exists('the caller decides whether to hide it');
  });

  test('the dismiss button without @onClose does not throw', async function (assert) {
    await render(hbs`<Woven::Alert @title="x" @closable={{true}} />`);
    await click('[data-test-wu-alert-close]');

    assert.dom(ALERT).exists();
  });

  test('attributes land on the root and a role passed in overrides alert', async function (assert) {
    await render(
      hbs`<Woven::Alert @title="x" role="status" class="extra" data-test-x />`,
    );

    assert.dom(ALERT).hasClass('extra');
    assert.dom(ALERT).hasClass('wu-alert');
    assert.dom(ALERT).hasAttribute('data-test-x');
    assert.dom(ALERT).hasAttribute('role', 'status');
  });
});
