import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';

// Only one dialog at a time; a second call while one is open is rejected, not queued.
/**
 * @service dialogs
 * Opens one confirm or alert dialog at a time from code and resolves with the answer.
 *
 * `Woven::DialogHost` renders the current dialog as `Woven::ConfirmModal`; the options use the same
 * names as its arguments: `title`, `subtitle`, `message`, `confirmText`, `cancelText`,
 * `confirmingText`, `confirmVariant`, `showCancel`, plus `onConfirm`. A call while a dialog is open
 * rejects instead of queuing. An `onConfirm` that returns a promise keeps the dialog open and busy
 * until it settles; a rejection or a throw keeps it open for a retry or cancel, and the call still
 * never rejects. Close and confirm are ignored while busy.
 *
 * @method confirm (options = {}) => Promise<boolean> - Opens a confirm dialog; resolves true on confirm, false on dismiss; rejects when a dialog is already open
 * @method alert (options = {}) => Promise<boolean> - `confirm` with `confirmText` "OK" unless given, and no cancel button
 * @method handleConfirm () - Runs `onConfirm`, then closes and resolves true; bound, passed by the host as the confirm callback
 * @method handleClose () - Closes and resolves false; bound, passed by the host as the close callback
 * @state current - Tracked options of the open dialog; null when closed
 * @state isConfirming - Tracked; true while `onConfirm` is pending
 * @state isOpen - True while a dialog is showing
 * @example js
 *   const confirmed = await this.dialogs.confirm({
 *     title: 'Archive unit?',
 *     message: 'Unit 1204 will leave the active list.',
 *     confirmText: 'Archive',
 *   });
 * @example js
 *   const deleted = await this.dialogs.confirm({
 *     title: 'Delete vendor',
 *     confirmText: 'Delete',
 *     confirmingText: 'Deleting...',
 *     confirmVariant: 'danger',
 *     onConfirm: () => this.api.delete(vendor),
 *   });
 * @example js
 *   await this.dialogs.alert({ title: 'Export ready', message: 'The CSV has been sent.' });
 * @since 1.0.0
 */
export default class DialogsService extends Service {
  @tracked current = null;
  @tracked isConfirming = false;

  get isOpen() {
    return this.current !== null;
  }

  // onConfirm throwing keeps the dialog open for retry; resolves true/false, never rejects.
  confirm(options = {}) {
    if (this.isOpen) {
      return Promise.reject(new Error('A dialog is already open'));
    }

    return new Promise((resolve) => {
      this.current = { ...options, resolve };
    });
  }

  // options: same shape as confirm(), minus the cancel button.
  alert(options = {}) {
    return this.confirm({
      confirmText: 'OK',
      ...options,
      showCancel: false,
    });
  }

  // @action binds this; host passes these straight through as callbacks.
  @action
  async handleConfirm() {
    const dialog = this.current;
    if (!dialog || this.isConfirming) {
      return;
    }

    if (dialog.onConfirm) {
      this.isConfirming = true;
      try {
        await dialog.onConfirm();
      } catch {
        // Stay open for retry/cancel; closing here undercuts the caller's own error toast.
        this.isConfirming = false;
        return;
      }
      this.isConfirming = false;
    }

    this.current = null;
    dialog.resolve(true);
  }

  @action
  handleClose() {
    const dialog = this.current;
    if (!dialog || this.isConfirming) {
      return;
    }

    this.current = null;
    dialog.resolve(false);
  }
}
