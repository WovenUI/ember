import Component from '@glimmer/component';
import { service } from '@ember/service';
import ConfirmModal from './confirm-modal.gjs';

/**
 * @component Woven::DialogHost
 * Renders the confirm and alert dialogs opened through the `dialogs` service.
 *
 * Mount it once in `application.hbs`, after the routed content. While `dialogs.current` is set it
 * renders one `Woven::ConfirmModal` from the dialog options and wires its close and confirm to the
 * service; with no open dialog it renders nothing. One dialog at a time: a second
 * `dialogs.confirm()` while one is open rejects. It takes no arguments and no attributes.
 *
 * @renders wu-modal
 * @example hbs
 *   <Woven::ToastRegion />
 *   <Woven::LayerHost />
 *   <Woven::TooltipHost />
 *   <Woven::DialogHost />
 * @example js
 *   const confirmed = await this.dialogs.confirm({
 *     title: 'Delete contact',
 *     message: 'This cannot be undone.',
 *     confirmText: 'Delete',
 *     confirmVariant: 'danger',
 *   });
 * @since 1.0.0
 */
export default class WovenDialogHostComponent extends Component {
  <template>
    {{#if this.dialogs.isOpen}}
      <ConfirmModal
        @open={{true}}
        @title={{this.dialogs.current.title}}
        @subtitle={{this.dialogs.current.subtitle}}
        @message={{this.dialogs.current.message}}
        @confirmText={{this.dialogs.current.confirmText}}
        @cancelText={{this.dialogs.current.cancelText}}
        @confirmingText={{this.dialogs.current.confirmingText}}
        @confirmVariant={{this.dialogs.current.confirmVariant}}
        @showCancel={{this.dialogs.current.showCancel}}
        @isConfirming={{this.dialogs.isConfirming}}
        @onClose={{this.dialogs.handleClose}}
        @onConfirm={{this.dialogs.handleConfirm}}
        data-test-wu-dialog-host
      />
    {{/if}}
  </template>

  @service dialogs;
}
