import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled, triggerEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import { resetDialogStateForTesting } from '@wovenui/ember/utils/dialog-focus';

const MODAL = '[data-test-wu-modal]';
const TITLE = '[data-test-wu-modal-title]';
const CLOSE = '[data-test-wu-modal-close]';
const BODY = '[data-test-wu-modal-body]';
const FOOTER = '[data-test-wu-modal-footer]';
// The modal is centered, so a click at the viewport origin lands on its backdrop.
const OUTSIDE = { clientX: 0, clientY: 0 };

module('Integration | Component | woven/modal', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.closed = 0;
    this.onClose = (...args) => {
      this.closed += 1;
      this.closeArgs = args;
    };
  });

  hooks.afterEach(function () {
    resetDialogStateForTesting();
  });

  test('a closed modal renders nothing', async function (assert) {
    await render(hbs`<Woven::Modal @open={{false}} @title="Edit" @onClose={{this.onClose}} />`);
    assert.dom(MODAL).doesNotExist();

    await render(hbs`<Woven::Modal @title="Edit" @onClose={{this.onClose}} />`);
    assert.dom(MODAL).doesNotExist('open defaults to false');
  });

  test('@bodyLabel names the body as a focusable scroll region', async function (assert) {
    this.set('label', undefined);
    await render(hbs`<Woven::Modal @open={{true}} @title="Terms" @bodyLabel={{this.label}} @onClose={{this.onClose}} />`);
    assert.dom(BODY).doesNotHaveAttribute('tabindex', 'no label, no tab stop');
    assert.dom(BODY).doesNotHaveAttribute('role');

    this.set('label', 'Terms text');
    await settled();
    assert.dom(BODY).hasAttribute('role', 'region');
    assert.dom(BODY).hasAttribute('tabindex', '0');
    assert.dom(BODY).hasAttribute('aria-label', 'Terms text');
  });

  test('@open mounts a modal dialog and false removes it', async function (assert) {
    this.set('open', false);
    await render(hbs`
      <Woven::Modal @open={{this.open}} @title="Edit" @onClose={{this.onClose}}>
        <:body><button type="button">Inside</button></:body>
      </Woven::Modal>
    `);

    this.set('open', true);
    await settled();
    assert.dom(`dialog${MODAL}`).exists();
    assert.true(document.querySelector(MODAL).open, 'the dialog is open');
    assert.true(document.querySelector(MODAL).matches(':modal'), 'as a modal');

    this.set('open', false);
    await settled();
    assert.dom(MODAL).doesNotExist();
    assert.strictEqual(this.closed, 0, 'closing from @open is not a close request');
  });

  test('it renders the kit modal with the animated modifier by default', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom(MODAL).hasAttribute('class', 'wu-modal animated');
  });

  test('@animated false drops the animated modifier', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @animated={{false}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom(MODAL).hasAttribute('class', 'wu-modal');
  });

  test('sizes map to kit width modifiers', async function (assert) {
    const cases = { sm: 'sm', lg: 'lg', xl: 'lg', full: 'full' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Modal @open={{true}} @size={{this.size}} @title="Edit" @onClose={{this.onClose}} />`);
      assert.dom(MODAL).hasAttribute('class', `wu-modal ${modifier} animated`, `${size} renders ${modifier}`);
    }
  });

  test('md and unknown sizes render the default width', async function (assert) {
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Modal @open={{true}} @size={{this.size}} @title="Edit" @onClose={{this.onClose}} />`);
      assert.dom(MODAL).hasAttribute('class', 'wu-modal animated', `${size} renders the default`);
    }
  });

  test('@title renders an h2 that names the dialog', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Cancel lease?" @onClose={{this.onClose}} />`);

    assert.dom(`.wu-modal-header h2${TITLE}`).hasClass('wu-modal-title').hasText('Cancel lease?');
    const id = document.querySelector(TITLE).id;
    assert.ok(id, 'the title has an id');
    assert.dom(MODAL).hasAttribute('aria-labelledby', id);
  });

  test('no title and no header block render no header and no name', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @onClose={{this.onClose}}>Body</Woven::Modal>`);

    assert.dom('.wu-modal-header').doesNotExist();
    assert.dom(CLOSE).doesNotExist();
    assert.dom(MODAL).doesNotHaveAttribute('aria-labelledby');
  });

  test('@subtitle renders a muted small line under the title', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Cancel lease?" @subtitle="Unit 1204" @onClose={{this.onClose}} />`);

    assert.dom('[data-test-wu-modal-subtitle]').hasText('Unit 1204');
    assert.dom('[data-test-wu-modal-subtitle]').hasClass('wu-text').hasClass('sm').hasClass('muted');
  });

  test('@subtitle needs @title', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @subtitle="Orphan" @onClose={{this.onClose}}>Body</Woven::Modal>`);

    assert.dom('[data-test-wu-modal-subtitle]').doesNotExist();
  });

  test('no @subtitle renders no subtitle', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom('[data-test-wu-modal-subtitle]').doesNotExist();
  });

  test('the close button requests close and the caller decides', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom(`button${CLOSE}`).hasClass('wu-modal-close').hasAttribute('aria-label', 'Close');
    await click(CLOSE);

    assert.strictEqual(this.closed, 1);
    assert.dom(MODAL).exists('it stays mounted while @open is true');
  });

  test('@showClose false hides the close button', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @showClose={{false}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom(CLOSE).doesNotExist();
    assert.dom(TITLE).exists();
  });

  test('the header block replaces title, subtitle and close, and yields the title id', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Ignored" @subtitle="Ignored too" @onClose={{this.onClose}}>
        <:header as |titleId|><h2 id={{titleId}} data-test-own-title>Custom</h2></:header>
        <:body>Body</:body>
      </Woven::Modal>
    `);

    assert.dom('.wu-modal-header [data-test-own-title]').hasText('Custom');
    assert.dom(TITLE).doesNotExist();
    assert.dom(CLOSE).doesNotExist();
    assert.dom('[data-test-wu-modal-subtitle]').doesNotExist();
    const id = document.querySelector('[data-test-own-title]').id;
    assert.ok(id.startsWith('wu-modal-title-'), 'the yielded id is the modal title id');
    assert.dom(MODAL).hasAttribute('aria-labelledby', id);
  });

  test('the header block alone still names the dialog', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @onClose={{this.onClose}}>
        <:header as |titleId|><h2 id={{titleId}}>Custom</h2></:header>
      </Woven::Modal>
    `);

    assert.dom(MODAL).hasAttribute('aria-labelledby', document.querySelector('.wu-modal-header h2').id);
  });

  test('the default block renders in the body', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}><p data-test-content>Text</p></Woven::Modal>
    `);

    assert.dom(`${BODY} [data-test-content]`).hasText('Text');
    assert.dom(BODY).hasClass('wu-modal-body');
  });

  test('the body block renders in the body', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}>
        <:body><p data-test-content>Named</p></:body>
      </Woven::Modal>
    `);

    assert.dom(`${BODY} [data-test-content]`).hasText('Named');
  });

  test('the body element renders even when empty', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} />`);

    assert.dom(BODY).exists();
    assert.dom(BODY).hasText('');
  });

  test('the footer block renders the kit footer, and none without it', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}>
        <:body>Body</:body>
        <:footer><button type="button" data-test-save>Save</button></:footer>
      </Woven::Modal>
    `);
    assert.dom(`footer${FOOTER}`).hasClass('wu-modal-footer');
    assert.dom(`${FOOTER} [data-test-save]`).hasText('Save');

    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}>Body</Woven::Modal>`);
    assert.dom(FOOTER).doesNotExist();
  });

  test('Escape requests close with no arguments and the caller decides', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} />`);

    await triggerEvent(MODAL, 'cancel');

    assert.strictEqual(this.closed, 1, 'the caller was asked to close');
    assert.deepEqual(this.closeArgs, [], 'onClose receives no arguments');
    assert.true(document.querySelector(MODAL).open, 'the dialog stays open while @open is true');
  });

  test('Escape followed by the caller closing removes the modal', async function (assert) {
    this.set('open', true);
    this.onClose = () => this.set('open', false);
    await render(hbs`<Woven::Modal @open={{this.open}} @title="Edit" @onClose={{this.onClose}} />`);

    await triggerEvent(MODAL, 'cancel');
    await settled();

    assert.dom(MODAL).doesNotExist();
  });

  test('@closeOnEsc false ignores Escape', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @closeOnEsc={{false}} @title="Edit" @onClose={{this.onClose}} />`);

    await triggerEvent(MODAL, 'cancel');

    assert.strictEqual(this.closed, 0);
    assert.true(document.querySelector(MODAL).open);
  });

  test('a backdrop click requests close, a click inside does not', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}>
        <:body><p data-test-content>Text</p></:body>
      </Woven::Modal>
    `);

    await click('[data-test-content]', OUTSIDE);
    assert.strictEqual(this.closed, 0, 'a click inside is ignored');

    await click(MODAL, OUTSIDE);
    assert.strictEqual(this.closed, 1, 'the backdrop click asked to close');
    assert.dom(MODAL).exists('the caller decides');
  });

  test('@closeOnBackdrop false ignores a backdrop click', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @closeOnBackdrop={{false}} @title="Edit" @onClose={{this.onClose}} />`);

    await click(MODAL, OUTSIDE);

    assert.strictEqual(this.closed, 0);
  });

  test('a close request without @onClose does not throw', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" />`);

    await click(CLOSE);
    await triggerEvent(MODAL, 'cancel');
    await click(MODAL, OUTSIDE);

    assert.dom(MODAL).exists();
  });

  test('it renders its own layer as the last child and registers it', async function (assert) {
    await render(hbs`
      <Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}}>
        <:body><button type="button" data-test-inside>Inside</button></:body>
        <:footer>F</:footer>
      </Woven::Modal>
    `);

    const dialog = document.querySelector(MODAL);
    const layer = dialog.querySelector(':scope > .wu-layer');
    assert.ok(layer, 'the modal renders a layer');
    assert.strictEqual(dialog.lastElementChild, layer, 'after the footer');
    const service = this.owner.lookup('service:layer');
    assert.strictEqual(service.elementFor(document.querySelector('[data-test-inside]')), layer);
  });

  test('...attributes land on the dialog', async function (assert) {
    await render(hbs`<Woven::Modal @open={{true}} @title="Edit" @onClose={{this.onClose}} class="custom" data-test-x="1" />`);

    assert.dom(MODAL).hasClass('wu-modal').hasClass('custom').hasAttribute('data-test-x', '1');
  });

  test('dialog-transition drops a pending enter when the flag turns back off', async function (assert) {
    const calls = [];
    this.onOpen = () => calls.push('open');
    this.onVisible = () => calls.push('visible');
    this.onHide = () => calls.push('hide');
    this.onHidden = () => calls.push('hidden');
    this.set('open', false);
    await render(hbs`
      <span
        hidden
        {{dialog-transition this.open onOpen=this.onOpen onVisible=this.onVisible onHide=this.onHide onHidden=this.onHidden}}
      ></span>
    `);
    calls.length = 0;

    this.set('open', true);
    this.set('open', false);
    await settled();

    assert.deepEqual(calls, ['hide', 'hidden'], 'the enter never ran; only the leave did');
  });
});
