import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { runTask, cancelTask } from 'ember-lifeline';

/**
 * @service notifications
 * Queues toast messages that `Woven::ToastRegion` renders.
 *
 * Each toast is `{ id, message, type }`. A toast with a duration above 0 removes itself after
 * that many milliseconds; a duration of 0 keeps it until `remove` or `clear`. `Woven::ToastRegion`
 * calls `pause` while the pointer or focus is in the region and `unpause` when both leave, so the
 * timers keep the time they had left.
 *
 * @method add (message, type = "info", duration = 4000) => id - Queues a toast and returns its id
 * @method success (message, duration = 4000) => id - Queues a success toast
 * @method info (message, duration = 4000) => id - Queues an info toast
 * @method warning (message, duration = 4000) => id - Queues a warning toast
 * @method error (message, duration = 0) => id - Queues an error toast, sticky by default
 * @method remove (id) - Dismisses one toast
 * @method clear () - Dismisses all toasts
 * @method pause () - Stops every auto-dismiss timer, keeping the time left
 * @method unpause () - Restarts the timers `pause` stopped
 * @state toasts - Tracked array of `{ id, message, type }` entries, oldest first
 * @example js
 *   this.notifications.success('Contact saved');
 *   const id = this.notifications.add('Syncing contacts', 'info', 0);
 *   this.notifications.remove(id);
 * @since 1.0.0
 */
export default class NotificationsService extends Service {
  @tracked toasts = [];

  #nextId = 0;
  #timers = new Map();
  #paused = false;

  add(message, type = 'info', duration = 4000) {
    const id = ++this.#nextId;
    this.toasts = [...this.toasts, { id, message, type }];

    if (duration > 0) {
      this.#timers.set(id, { left: duration });
      if (!this.#paused) this.#arm(id);
    }

    return id;
  }

  #arm(id) {
    const timer = this.#timers.get(id);
    timer.due = Date.now() + timer.left;
    timer.token = runTask(this, () => this.remove(id), timer.left);
  }

  #disarm(timer) {
    if (timer.token === undefined) return;
    cancelTask(this, timer.token);
    timer.token = undefined;
    timer.left = Math.max(0, timer.due - Date.now());
  }

  pause() {
    if (this.#paused) return;
    this.#paused = true;
    this.#timers.forEach((timer) => this.#disarm(timer));
  }

  unpause() {
    if (!this.#paused) return;
    this.#paused = false;
    this.#timers.forEach((_, id) => this.#arm(id));
  }

  success(message, duration) {
    return this.add(message, 'success', duration);
  }

  info(message, duration) {
    return this.add(message, 'info', duration);
  }

  error(message, duration = 0) {
    return this.add(message, 'error', duration);
  }

  warning(message, duration) {
    return this.add(message, 'warning', duration);
  }

  remove(id) {
    const timer = this.#timers.get(id);
    if (timer) this.#disarm(timer);
    this.#timers.delete(id);
    this.toasts = this.toasts.filter((t) => t.id !== id);
  }

  clear() {
    this.#timers.forEach((timer) => this.#disarm(timer));
    this.#timers.clear();
    this.toasts = [];
  }
}
