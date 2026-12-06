import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  settled,
  click,
  triggerEvent,
  waitUntil,
} from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import { resetDialogStateForTesting } from '@wovenui/ember/utils/dialog-focus';

const HOST = '[data-test-wu-dialog-host]';
const CONFIRM = '[data-test-wu-confirm-modal-confirm]';
const CANCEL = '[data-test-wu-confirm-modal-cancel]';

function deferred() {
  let resolve;
  let reject;
  const promise = new Promise((res, rej) => {
    resolve = res;
    reject = rej;
  });
  return { promise, resolve, reject };
}

module('Integration | Component | woven/dialog-host', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.dialogs = this.owner.lookup('service:dialogs');
  });

  hooks.afterEach(function () {
    resetDialogStateForTesting();
  });

  test('it renders nothing while no dialog is open', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    assert.dom(HOST).doesNotExist();
    assert.false(this.dialogs.isOpen);
  });

  test('confirm() opens a confirm modal with every option passed through', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    this.dialogs.confirm({
      title: 'Delete vendor',
      subtitle: 'Acme Plumbing',
      message: 'This cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Keep',
      confirmVariant: 'danger',
    });
    await settled();

    assert.dom(HOST).exists();
    assert.true(document.querySelector(HOST).open, 'the dialog is open');
    assert.dom(HOST).hasAttribute('role', 'alertdialog');
    assert.dom(HOST).hasClass('danger', 'confirmVariant reaches the modal');
    assert.dom('[data-test-wu-modal-title]').hasText('Delete vendor');
    assert.dom('[data-test-wu-confirm-modal-subject]').hasText('Acme Plumbing');
    assert.dom('[data-test-wu-confirm-modal-message]').hasText('This cannot be undone.');
    assert.dom(CONFIRM).hasText('Delete');
    assert.dom(CANCEL).hasText('Keep');
  });

  test('confirming resolves true and closes the dialog', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    const result = this.dialogs.confirm({ title: 'Publish?' });
    await settled();
    await click(CONFIRM);

    assert.true(await result);
    assert.dom(HOST).doesNotExist();
    assert.false(this.dialogs.isOpen);
  });

  test('cancel resolves false and closes the dialog', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    const result = this.dialogs.confirm({ title: 'Publish?' });
    await settled();
    await click(CANCEL);

    assert.false(await result);
    assert.dom(HOST).doesNotExist();
  });

  test('Escape resolves false and closes the dialog', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    const result = this.dialogs.confirm({ title: 'Publish?' });
    await settled();
    await triggerEvent(HOST, 'cancel');

    assert.false(await result);
    assert.dom(HOST).doesNotExist();
  });

  test('a second confirm while one is open is rejected and the first stays open', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    const first = this.dialogs.confirm({ title: 'First' });
    await settled();

    await assert.rejects(this.dialogs.confirm({ title: 'Second' }), /A dialog is already open/);
    await settled();
    assert.dom('[data-test-wu-modal-title]').hasText('First');

    await click(CANCEL);
    assert.false(await first);
  });

  test('alert() shows a single OK button and resolves true', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    const result = this.dialogs.alert({ title: 'Export ready', message: 'Your file is ready.' });
    await settled();

    assert.dom(HOST).exists();
    assert.dom(CANCEL).doesNotExist('no cancel button');
    assert.dom(CONFIRM).hasText('OK');
    assert.dom('[data-test-wu-confirm-modal-message]').hasText('Your file is ready.');

    await click(CONFIRM);
    assert.true(await result);
    assert.dom(HOST).doesNotExist();
  });

  test('alert() keeps a custom confirmText but never a cancel button', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);

    this.dialogs.alert({ title: 'Done', confirmText: 'Got it', showCancel: true });
    await settled();

    assert.dom(CONFIRM).hasText('Got it');
    assert.dom(CANCEL).doesNotExist();
  });

  test('a pending onConfirm shows the busy state, blocks dismissal, then resolves true', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);
    const pending = deferred();

    const result = this.dialogs.confirm({
      title: 'Delete',
      confirmText: 'Delete',
      confirmingText: 'Deleting...',
      onConfirm: () => pending.promise,
    });
    await settled();
    await click(CONFIRM);

    assert.true(this.dialogs.isConfirming);
    assert.dom(CONFIRM).hasText('Deleting...');
    assert.dom(CONFIRM).hasAttribute('aria-busy', 'true');
    assert.dom(CONFIRM).isDisabled();
    assert.dom(CANCEL).isDisabled();

    await triggerEvent(HOST, 'cancel');
    assert.dom(HOST).exists('Escape is ignored while confirming');

    pending.resolve();
    await waitUntil(() => !document.querySelector(HOST));

    assert.true(await result);
    assert.false(this.dialogs.isConfirming);
  });

  test('an onConfirm that throws keeps the dialog open and clears the busy state', async function (assert) {
    await render(hbs`<Woven::DialogHost />`);
    const pending = deferred();
    let settledWith = 'pending';

    const result = this.dialogs.confirm({
      title: 'Delete',
      confirmText: 'Delete',
      onConfirm: () => pending.promise,
    });
    result.then((value) => {
      settledWith = value;
    });
    await settled();
    await click(CONFIRM);
    assert.dom(CONFIRM).isDisabled('busy while the handler runs');

    pending.reject(new Error('Server error'));
    await waitUntil(() => !this.dialogs.isConfirming);
    await settled();

    assert.dom(HOST).exists('the dialog stays open for retry');
    assert.dom(CONFIRM).isNotDisabled();
    assert.dom(CONFIRM).doesNotHaveAttribute('aria-busy');
    assert.dom(CONFIRM).hasText('Delete');
    assert.dom(CANCEL).isNotDisabled();
    assert.strictEqual(settledWith, 'pending', 'the promise has not resolved');

    await click(CANCEL);
    assert.false(await result, 'cancel after the failure resolves false');
  });
});
