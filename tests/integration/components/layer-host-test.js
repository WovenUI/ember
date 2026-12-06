import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import { resetDialogStateForTesting } from '@wovenui/ember/utils/dialog-focus';

const HOST = '[data-test-wu-layer]';

module('Integration | Component | woven/layer-host', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.layer = this.owner.lookup('service:layer');
  });

  hooks.afterEach(function () {
    resetDialogStateForTesting();
  });

  test('it renders an empty kit layer', async function (assert) {
    await render(hbs`<Woven::LayerHost />`);

    assert.dom(HOST).hasAttribute('class', 'wu-layer');
    assert.strictEqual(document.querySelector(HOST).childElementCount, 0);
  });

  test('it registers itself as the body layer of the service', async function (assert) {
    await render(hbs`<Woven::LayerHost />`);

    const host = document.querySelector(HOST);
    assert.strictEqual(this.layer.host, host, 'the service holds the host');
    assert.strictEqual(this.layer.element, host, 'element resolves to the host');
    assert.strictEqual(this.layer.elementFor(null), host, 'no trigger resolves to the host');
  });

  test('a trigger outside any dialog resolves to the body layer', async function (assert) {
    await render(hbs`
      <Woven::LayerHost />
      <button type="button" data-test-outside>Outside</button>
    `);

    assert.strictEqual(
      this.layer.elementFor(document.querySelector('[data-test-outside]')),
      document.querySelector(HOST),
    );
  });

  test('it unregisters when destroyed, and the service falls back to a body layer', async function (assert) {
    this.set('show', true);
    await render(hbs`{{#if this.show}}<Woven::LayerHost />{{/if}}`);
    const host = document.querySelector(HOST);
    assert.strictEqual(this.layer.host, host);

    this.set('show', false);
    await settled();

    assert.strictEqual(this.layer.host, null, 'the host is cleared');
    const fallback = this.layer.element;
    assert.notStrictEqual(fallback, host, 'the removed host is not returned');
    assert.true(fallback.classList.contains('wu-layer'), 'the fallback is a kit layer');
    assert.strictEqual(fallback.parentElement, document.body, 'on the body');
  });

  test('unregistering another element keeps the host', async function (assert) {
    await render(hbs`<Woven::LayerHost />`);
    const host = document.querySelector(HOST);

    this.layer.unregister(document.createElement('div'));

    assert.strictEqual(this.layer.host, host);
  });

  test('a trigger inside an open modal resolves to the dialog layer', async function (assert) {
    this.noop = () => {};
    await render(hbs`
      <Woven::LayerHost />
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.noop}}>
        <:body><button type="button" data-test-inside>Inside</button></:body>
      </Woven::Modal>
    `);

    const dialog = document.querySelector('[data-test-wu-modal]');
    const dialogLayer = dialog.querySelector(':scope > .wu-layer');
    assert.strictEqual(
      this.layer.elementFor(document.querySelector('[data-test-inside]')),
      dialogLayer,
      'the dialog layer wins over the body layer',
    );
    assert.strictEqual(this.layer.dialogLayers.get(dialog), dialogLayer, 'the modal registered it');
  });

  test('closing the modal unregisters its layer', async function (assert) {
    this.noop = () => {};
    this.set('open', true);
    await render(hbs`
      <Woven::LayerHost />
      <Woven::Modal @open={{this.open}} @title="Edit" @onClose={{this.noop}}>
        <:body><button type="button">Inside</button></:body>
      </Woven::Modal>
    `);
    const dialog = document.querySelector('[data-test-wu-modal]');
    assert.true(this.layer.dialogLayers.has(dialog));

    this.set('open', false);
    await settled();

    assert.false(this.layer.dialogLayers.has(dialog), 'the dialog layer is gone');
  });

  test('...attributes land on the layer', async function (assert) {
    await render(hbs`<Woven::LayerHost class="custom" data-test-x="1" />`);

    assert.dom(HOST).hasClass('wu-layer');
    assert.dom(HOST).hasClass('custom');
    assert.dom(HOST).hasAttribute('data-test-x', '1');
  });
});
