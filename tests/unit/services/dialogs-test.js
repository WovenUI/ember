import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';

module('Unit | Service | dialogs', function (hooks) {
  setupTest(hooks);

  test('confirm and close requests with no dialog open do nothing', async function (assert) {
    const service = this.owner.lookup('service:dialogs');

    await service.handleConfirm();
    service.handleClose();

    assert.strictEqual(service.current, null);
    assert.false(service.isConfirming);
  });

  test('while onConfirm is pending, a second confirm and a close are ignored', async function (assert) {
    const service = this.owner.lookup('service:dialogs');
    let calls = 0;
    let finish;
    const result = service.confirm({
      title: 'Delete',
      onConfirm: () => {
        calls += 1;
        return new Promise((resolve) => (finish = resolve));
      },
    });

    const confirming = service.handleConfirm();
    assert.true(service.isConfirming, 'busy');

    await service.handleConfirm();
    service.handleClose();
    assert.strictEqual(calls, 1, 'onConfirm ran once');
    assert.true(service.isOpen, 'the close request was ignored');

    finish();
    await confirming;
    assert.true(await result, 'the first confirm resolves true');
    assert.false(service.isOpen);
  });
});
