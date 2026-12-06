import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import WovenDialogBaseComponent from './-dialog-base.js';
import { on } from '@ember/modifier';
import dialogModifier from '../modifiers/dialog.js';
import Button from './button.gjs';

/**
 * @component Woven::ConfirmModal
 * Asks the user to confirm or cancel one action in a native modal `dialog`.
 *
 * Renders only while `@open` is true, as a modal `dialog` with `role="alertdialog"`, labeled by
 * the title and described by the message. While `@isConfirming` is set the confirm button shows
 * a spinner, both buttons disable, and Escape, a click outside and cancel are all ignored, so a
 * pending request never resolves against a closed dialog. The dialog holds its own `wu-layer`,
 * so menus and tooltips opened inside it stay interactive. For a promise based flow without
 * markup, use the `dialogs` service through `Woven::DialogHost`.
 *
 * @renders wu-modal, wu-confirm-modal, wu-confirm-modal-title, wu-confirm-modal-subject, wu-confirm-modal-message, wu-confirm-modal-actions
 * @arg open {boolean} [false] - Renders the dialog while true
 * @arg title {string} - Dialog title in `wu-confirm-modal-title` (`h2`); also the accessible name
 * @arg subtitle {string} - Subject line under the title, naming the object the action applies to
 * @arg message {string} - Muted body text; also the accessible description; a default block renders after it
 * @arg confirmText {string} [Confirm] - Confirm button label
 * @arg cancelText {string} [I changed my mind] - Cancel button label
 * @arg confirmingText {string} - Confirm label while `@isConfirming`; defaults to `@confirmText`
 * @arg confirmVariant {string} [brand] - `Woven::Button` variant of the confirm button; `danger` also adds the kit `danger` modifier to the dialog
 * @arg showCancel {boolean} [true] - Set false for an alert with a single button
 * @arg isConfirming {boolean} [false] - Pending state: spinner on confirm, both buttons disabled, every dismiss path blocked
 * @arg closeOnBackdrop {boolean} [true] - Set false to ignore clicks outside the dialog
 * @arg closeOnEsc {boolean} [true] - Set false to ignore Escape
 * @arg animated {boolean} [true] - Kit `animated` modifier: fade and scale in when the user allows motion
 * @callback onConfirm () - Confirm pressed; ignored while confirming
 * @callback onClose () - Cancel, a click outside or Escape; ignored while confirming
 * @block default - Extra body content after the message
 * @block actions - Replaces the cancel and confirm buttons inside `wu-confirm-modal-actions`
 * @attribute ...attributes - Lands on the `dialog` element
 * @state aria-labelledby - Points at the title while `@title` is set
 * @state aria-describedby - Points at the message while `@message` is set
 * @example hbs
 *   <Woven::ConfirmModal
 *     @open={{this.confirmOpen}}
 *     @title="Publish listing?"
 *     @message="Unit 1204 will become visible on all connected portals."
 *     @confirmText="Publish"
 *     @onClose={{this.close}}
 *     @onConfirm={{this.publish}}
 *   />
 * @example hbs
 *   <Woven::ConfirmModal
 *     @open={{this.deleteOpen}}
 *     @title="Delete vendor"
 *     @message="This cannot be undone."
 *     @confirmText="Delete"
 *     @confirmVariant="danger"
 *     @isConfirming={{this.deleting}}
 *     @confirmingText="Deleting..."
 *     @onClose={{this.close}}
 *     @onConfirm={{this.delete}}
 *   />
 * @example hbs
 *   <Woven::ConfirmModal @open={{this.alertOpen}} @title="Export ready" @confirmText="OK" @showCancel={{false}} @onClose={{this.close}} @onConfirm={{this.close}} />
 * @since 1.0.0
 */
export default class WovenConfirmModalComponent extends WovenDialogBaseComponent {
  <template>
    {{!-- Use @confirmText/@cancelText, or <:actions> for custom buttons; @showCancel={{false}} is an alert. --}}
    {{#if @open}}
      <dialog
        class={{this.classes}}
        role="alertdialog"
        aria-labelledby={{if @title this.titleId}}
        aria-describedby={{if @message this.messageId}}
        data-test-wu-modal
        data-test-wu-confirm-modal
        {{dialogModifier
          true
          onClose=this.close
          closeOnEsc=this.allowEsc
          closeOnBackdrop=this.allowBackdrop
        }}
        ...attributes
      >
        {{#if @title}}
          <h2 id={{this.titleId}} class="wu-confirm-modal-title" data-test-wu-modal-title>
            {{@title}}
          </h2>
        {{/if}}
        {{#if @subtitle}}
          <p class="wu-confirm-modal-subject" data-test-wu-confirm-modal-subject>
            {{@subtitle}}
          </p>
        {{/if}}
        {{#if @message}}
          <p
            id={{this.messageId}}
            class="wu-confirm-modal-message"
            data-test-wu-confirm-modal-message
          >{{@message}}</p>
        {{/if}}
        {{yield}}

        <div class="wu-confirm-modal-actions">
          {{#if (has-block "actions")}}
            {{yield to="actions"}}
          {{else}}
            {{#if this.showCancel}}
              <Button
                @variant="subtle"
                @text={{this.cancelText}}
                @disabled={{this.isConfirming}}
                data-test-wu-confirm-modal-cancel
                {{on "click" this.close}}
              />
            {{/if}}
            {{! @loading already implies disabled, see button.js isDisabled. }}
            <Button
              @variant={{this.confirmVariant}}
              @text={{if this.isConfirming this.confirmingText this.confirmText}}
              @loading={{this.isConfirming}}
              data-test-wu-confirm-modal-confirm
              {{on "click" this.confirm}}
            />
          {{/if}}
        </div>

        {{! Menus and tooltips opened inside the dialog render here; outside it they would be inert. }}
        <div class="wu-layer"></div>
      </dialog>
    {{/if}}
  </template>

  titleId = `wu-confirm-title-${guidFor(this)}`;
  messageId = `wu-confirm-message-${guidFor(this)}`;

  get classes() {
    const parts = ['wu-modal', 'wu-confirm-modal'];
    if (this.confirmVariant === 'danger') {
      parts.push('danger');
    }
    if (this.animated) {
      parts.push('animated');
    }
    return parts.join(' ');
  }

  get confirmText() {
    return this.args.confirmText ?? 'Confirm';
  }

  get cancelText() {
    return this.args.cancelText ?? 'I changed my mind';
  }

  get confirmingText() {
    return this.args.confirmingText ?? this.confirmText;
  }

  get showCancel() {
    return this.args.showCancel !== false;
  }

  get confirmVariant() {
    return this.args.confirmVariant ?? 'brand';
  }

  get isConfirming() {
    return Boolean(this.args.isConfirming);
  }

  // Dismissing mid-confirm would resolve the caller's request against a gone dialog.
  get allowEsc() {
    return !this.isConfirming && this.args.closeOnEsc !== false;
  }

  get allowBackdrop() {
    return !this.isConfirming && this.closeOnBackdrop;
  }

  @action
  close() {
    if (this.isConfirming) {
      /* istanbul ignore next: cancel is natively disabled and Escape and backdrop are off while confirming */
      return;
    }
    this.args.onClose?.();
  }

  @action
  confirm() {
    if (this.isConfirming) {
      /* istanbul ignore next: the confirm button is natively disabled while confirming */
      return;
    }
    this.args.onConfirm?.();
  }
}
