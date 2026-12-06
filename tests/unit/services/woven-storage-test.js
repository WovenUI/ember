import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';

module('Unit | Service | woven-storage', function (hooks) {
  setupTest(hooks);

  const KEY = 'unit-test-layout';

  hooks.beforeEach(function () {
    this.service = this.owner.lookup('service:woven-storage');
    this.original = {
      getItem: Storage.prototype.getItem,
      setItem: Storage.prototype.setItem,
      removeItem: Storage.prototype.removeItem,
    };
  });

  hooks.afterEach(function () {
    Storage.prototype.getItem = this.original.getItem;
    Storage.prototype.setItem = this.original.setItem;
    Storage.prototype.removeItem = this.original.removeItem;
    localStorage.removeItem(`woven-${KEY}`);
    localStorage.removeItem(`woven-7-${KEY}`);
  });

  test('set stores JSON under the default prefixed key and get parses it', function (assert) {
    this.service.set(KEY, { hidden: ['email'] });

    assert.strictEqual(
      localStorage.getItem(`woven-${KEY}`),
      '{"hidden":["email"]}',
    );
    assert.deepEqual(this.service.get(KEY), { hidden: ['email'] });
  });

  test('get returns the default for a missing key', function (assert) {
    assert.strictEqual(this.service.get(KEY), null);
    assert.deepEqual(this.service.get(KEY, {}), {});
  });

  test('get returns the default when the stored value is not valid JSON', function (assert) {
    localStorage.setItem(`woven-${KEY}`, '{not json');

    assert.strictEqual(this.service.get(KEY, 'fallback'), 'fallback');
  });

  test('keyPrefix scopes keys per user', function (assert) {
    this.service.keyPrefix = 'woven-7-';
    this.service.set(KEY, [1, 2]);

    assert.strictEqual(localStorage.getItem(`woven-7-${KEY}`), '[1,2]');
    assert.strictEqual(localStorage.getItem(`woven-${KEY}`), null);
    assert.deepEqual(this.service.get(KEY), [1, 2]);
  });

  test('remove deletes the prefixed key', function (assert) {
    this.service.set(KEY, 1);
    this.service.remove(KEY);

    assert.strictEqual(localStorage.getItem(`woven-${KEY}`), null);
    assert.strictEqual(this.service.get(KEY, 'gone'), 'gone');
  });

  test('a failing storage is swallowed by get, set and remove', function (assert) {
    const fail = () => {
      throw new Error('storage unavailable');
    };
    Storage.prototype.getItem = fail;
    Storage.prototype.setItem = fail;
    Storage.prototype.removeItem = fail;

    assert.strictEqual(this.service.get(KEY, 'fallback'), 'fallback');
    this.service.set(KEY, 1);
    this.service.remove(KEY);
    assert.ok(true, 'set and remove did not throw');
  });
});
