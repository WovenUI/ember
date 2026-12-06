import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, triggerEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import { resetDialogStateForTesting } from '@wovenui/ember/utils/dialog-focus';

// The modal is centered, so a click at the viewport origin lands on its backdrop.
const OUTSIDE = { clientX: 0, clientY: 0 };

module('Integration | Component | woven/confirm-modal', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.closed = 0;
    this.onClose = () => {
      this.closed += 1;
    };
    this.confirming = false;
    this.allowEsc = true;
    this.allowBackdrop = true;
  });

  hooks.afterEach(function () {
    resetDialogStateForTesting();
  });

  async function renderModal() {
    await render(hbs`
      <Woven::ConfirmModal
        @open={{true}}
        @title="Delete lease"
        @message="This cannot be undone."
        @isConfirming={{this.confirming}}
        @closeOnEsc={{this.allowEsc}}
        @closeOnBackdrop={{this.allowBackdrop}}
        @onClose={{this.onClose}}
      />
    `);
  }

  test('Escape requests close while idle, and not while confirming', async function (assert) {
    await renderModal();
    await triggerEvent('[data-test-wu-confirm-modal]', 'cancel');
    assert.strictEqual(this.closed, 1, 'Escape asked the caller to close');

    this.set('confirming', true);
    await triggerEvent('[data-test-wu-confirm-modal]', 'cancel');
    assert.strictEqual(this.closed, 1, 'no close request mid-confirm');
    assert.true(
      document.querySelector('[data-test-wu-confirm-modal]').open,
      'the dialog stays open',
    );
  });

  test('closeOnEsc false ignores Escape', async function (assert) {
    this.allowEsc = false;
    await renderModal();
    await triggerEvent('[data-test-wu-confirm-modal]', 'cancel');
    assert.strictEqual(this.closed, 0);
  });

  test('a backdrop click requests close while idle, and not while confirming or opted out', async function (assert) {
    await renderModal();
    await click('[data-test-wu-confirm-modal-message]', OUTSIDE);
    assert.strictEqual(this.closed, 0, 'a click inside does not close it');
    await click('[data-test-wu-confirm-modal]', OUTSIDE);
    assert.strictEqual(this.closed, 1, 'the backdrop click asked to close');

    this.set('confirming', true);
    await click('[data-test-wu-confirm-modal]', OUTSIDE);
    assert.strictEqual(this.closed, 1, 'ignored mid-confirm');

    this.set('confirming', false);
    this.set('allowBackdrop', false);
    await click('[data-test-wu-confirm-modal]', OUTSIDE);
    assert.strictEqual(this.closed, 1, 'ignored when the caller opts out');
  });

  test('@subtitle renders the subject line under the title', async function (assert) {
    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Delete lease" @subtitle="Unit 1204" />
    `);

    assert
      .dom('[data-test-wu-confirm-modal-subject]')
      .hasClass('wu-confirm-modal-subject')
      .hasText('Unit 1204');
  });

  test('button labels default and follow @confirmText and @cancelText', async function (assert) {
    await render(hbs`<Woven::ConfirmModal @open={{true}} @title="Go" />`);
    assert.dom('[data-test-wu-confirm-modal-confirm]').hasText('Confirm');
    assert.dom('[data-test-wu-confirm-modal-cancel]').hasText('I changed my mind');

    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Go" @confirmText="Publish" @cancelText="Keep draft" />
    `);
    assert.dom('[data-test-wu-confirm-modal-confirm]').hasText('Publish');
    assert.dom('[data-test-wu-confirm-modal-cancel]').hasText('Keep draft');
  });

  test('@confirmingText labels the pending confirm button', async function (assert) {
    await render(hbs`
      <Woven::ConfirmModal
        @open={{true}}
        @title="Delete"
        @confirmText="Delete"
        @confirmingText="Deleting..."
        @isConfirming={{true}}
      />
    `);

    assert.dom('[data-test-wu-confirm-modal-confirm]').hasText('Deleting...').isDisabled();
    assert.dom('[data-test-wu-confirm-modal-cancel]').isDisabled();
  });

  test('@confirmVariant danger styles the confirm button and the dialog', async function (assert) {
    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Delete" @confirmVariant="danger" />
    `);

    assert.dom('[data-test-wu-confirm-modal]').hasClass('danger');
    assert.dom('[data-test-wu-confirm-modal-confirm]').hasClass('danger');
  });

  test('@showCancel false leaves a single button', async function (assert) {
    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Export ready" @confirmText="OK" @showCancel={{false}} />
    `);

    assert.dom('[data-test-wu-confirm-modal-cancel]').doesNotExist();
    assert.dom('[data-test-wu-confirm-modal-confirm]').hasText('OK');
  });

  test('@animated adds the animated modifier unless false', async function (assert) {
    await render(hbs`<Woven::ConfirmModal @open={{true}} @title="Go" />`);
    assert.dom('[data-test-wu-confirm-modal]').hasClass('animated');

    await render(hbs`<Woven::ConfirmModal @open={{true}} @title="Go" @animated={{false}} />`);
    assert.dom('[data-test-wu-confirm-modal]').doesNotHaveClass('animated');
  });

  test('@onConfirm fires on confirm', async function (assert) {
    let confirmed = 0;
    this.onConfirm = () => confirmed++;
    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Publish?" @onConfirm={{this.onConfirm}} />
    `);

    await click('[data-test-wu-confirm-modal-confirm]');
    assert.strictEqual(confirmed, 1);
  });

  test('the default block renders after the message and the actions block replaces the buttons', async function (assert) {
    await render(hbs`
      <Woven::ConfirmModal @open={{true}} @title="Delete" @message="Gone for good.">
        <:default><p data-test-extra>Two files are attached.</p></:default>
        <:actions><button type="button" data-test-own-action>Archive instead</button></:actions>
      </Woven::ConfirmModal>
    `);

    const message = document.querySelector('[data-test-wu-confirm-modal-message]');
    const extra = document.querySelector('[data-test-extra]');
    assert.true(
      Boolean(message.compareDocumentPosition(extra) & Node.DOCUMENT_POSITION_FOLLOWING),
      'block content follows the message',
    );
    assert.dom('.wu-confirm-modal-actions [data-test-own-action]').exists();
    assert.dom('[data-test-wu-confirm-modal-confirm]').doesNotExist();
    assert.dom('[data-test-wu-confirm-modal-cancel]').doesNotExist();
  });
});
