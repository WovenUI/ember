import Service from '@ember/service';

// Browser-local store for kit UI state such as table layouts. The host app sets
// `keyPrefix` to scope keys per user; left unset, keys are global to the browser.
/**
 * @service woven-storage
 * Keeps kit UI state, such as data table layouts, in the browser's `localStorage` as JSON.
 *
 * Injected as `@service wovenStorage;`. Every key is prefixed with `keyPrefix`, `woven-` by default.
 * The host app sets `keyPrefix` to scope keys per user; left at the default, keys are shared by
 * everyone using the browser. Storage errors are swallowed: an unreadable or unparsable value
 * returns the default, a failed write or remove does nothing.
 *
 * @method get (key, defaultValue = null) => value - The parsed value under the prefixed key, else `defaultValue`
 * @method set (key, value) - Stores the value as JSON
 * @method remove (key) - Deletes the key
 * @state keyPrefix - Plain property prepended to every key; set it once, for example after sign-in
 * @example js
 *   this.wovenStorage.keyPrefix = `woven-${user.id}-`;
 * @example js
 *   this.wovenStorage.set('table-units', { hidden: ['email'] });
 *   const layout = this.wovenStorage.get('table-units', {});
 *   this.wovenStorage.remove('table-units');
 * @since 1.0.0
 */
export default class WovenStorageService extends Service {
  keyPrefix = 'woven-';

  _key(key) {
    return `${this.keyPrefix}${key}`;
  }

  get(key, defaultValue = null) {
    try {
      const raw = localStorage.getItem(this._key(key));
      return raw !== null ? JSON.parse(raw) : defaultValue;
    } catch {
      return defaultValue;
    }
  }

  set(key, value) {
    try {
      localStorage.setItem(this._key(key), JSON.stringify(value));
    } catch {
      // storage full or unavailable
    }
  }

  remove(key) {
    try {
      localStorage.removeItem(this._key(key));
    } catch {
      // storage unavailable
    }
  }
}
