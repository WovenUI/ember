import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { runTask } from 'ember-lifeline';

/**
 * @service notifications
 * Queues toast messages that `Woven::ToastRegion` renders.
 *
 * Each toast is `{ id, message, type }`. A toast with a duration above 0 removes itself after
 * that many milliseconds; a duration of 0 keeps it until `remove` or `clear`.
 *
 * @method add (message, type = "info", duration = 4000) => id - Queues a toast and returns its id
 * @method success (message, duration = 4000) => id - Queues a success toast
 * @method info (message, duration = 4000) => id - Queues an info toast
 * @method warning (message, duration = 4000) => id - Queues a warning toast
 * @method error (message, duration = 0) => id - Queues an error toast, sticky by default
 * @method remove (id) - Dismisses one toast
 * @method clear () - Dismisses all toasts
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

  add(message, type = 'info', duration = 4000) {
    const id = ++this.#nextId;
    this.toasts = [...this.toasts, { id, message, type }];

    if (duration > 0) {
      runTask(this, () => this.remove(id), duration);
    }

    return id;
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
    this.toasts = this.toasts.filter((t) => t.id !== id);
  }

  clear() {
    this.toasts = [];
  }
}
