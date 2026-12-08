import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, triggerEvent, focus, blur, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

module('Integration | Component | woven/toast-region', function (hooks) {
  setupRenderingTest(hooks);

  test('renders the toast region', async function (assert) {
    await render(hbs`<Woven::ToastRegion />`);
    assert.dom('[data-test-wu-toast-region]').exists();
  });

  test('shows toasts from notifications service', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    notifications.success('Task complete!', 0);
    notifications.error('Something failed', 0);

    await render(hbs`<Woven::ToastRegion />`);

    assert.dom('[data-test-toast]').exists({ count: 2 });
  });

  test('maps service types onto kit variants', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    notifications.error('Something failed', 0);
    notifications.success('Done', 0);

    await render(hbs`<Woven::ToastRegion />`);

    assert.dom('[data-test-toast-type="error"]').hasClass('danger');
    assert.dom('[data-test-toast-type="success"]').hasClass('success');
  });

  test('dismisses a toast', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    notifications.info('Heads up', 0);

    await render(hbs`<Woven::ToastRegion />`);
    assert.dom('[data-test-toast]').exists({ count: 1 });

    await click('[data-test-toast-dismiss]');

    assert.dom('[data-test-toast]').doesNotExist();
  });

  test('applies a position modifier', async function (assert) {
    await render(hbs`<Woven::ToastRegion @position="top-end" />`);
    assert.dom('[data-test-wu-toast-region]').hasClass('top-end');
  });

  test('shows no toasts when service is empty', async function (assert) {
    await render(hbs`<Woven::ToastRegion />`);
    assert.dom('[data-test-toast]').doesNotExist();
  });

  test('pauses the timers while the pointer is in the region', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    await render(hbs`<Woven::ToastRegion />`);

    notifications.success('Saved', 50);
    await triggerEvent('[data-test-wu-toast-region]', 'mouseenter');
    assert.dom('[data-test-toast]').exists('kept while hovered');

    await triggerEvent('[data-test-wu-toast-region]', 'mouseleave');
    await settled();
    assert.dom('[data-test-toast]').doesNotExist('gone after the pointer leaves');
  });

  test('pauses the timers while focus is in the region', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    await render(hbs`<Woven::ToastRegion />`);

    notifications.success('Saved', 50);
    await focus('[data-test-toast-dismiss]');
    assert.dom('[data-test-toast]').exists('kept while focused');

    await blur('[data-test-toast-dismiss]');
    await settled();
    assert.dom('[data-test-toast]').doesNotExist('gone after focus leaves');
  });

  test('dismissing a toast resumes the other timers', async function (assert) {
    const notifications = this.owner.lookup('service:notifications');
    await render(hbs`<Woven::ToastRegion />`);

    notifications.info('Heads up', 0);
    notifications.success('Saved', 50);
    await triggerEvent('[data-test-wu-toast-region]', 'mouseenter');
    await click('[data-test-toast-type="info"] [data-test-toast-dismiss]');

    assert.dom('[data-test-toast]').doesNotExist('both gone');
  });
});
