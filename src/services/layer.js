import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';

// Tests and pages without Woven::LayerHost fall back to a div on body.
let fallback = null;

function fallbackElement() {
  if (!fallback) {
    fallback = document.createElement('div');
    fallback.className = 'wu-layer';
    document.body.append(fallback);
  }
  return fallback;
}

// Hosts for anchored kit elements (menus, popovers, tooltips), so they escape
// overflow clipping. A modal dialog makes everything outside it inert, so an
// overlay whose trigger sits in an open dialog renders into that dialog's layer.
/**
 * @service layer
 * Hosts anchored overlays (menus, popovers, tooltips) at body level, or inside the open dialog that holds their trigger.
 *
 * A body-level host escapes overflow clipping. A modal dialog makes everything outside it inert, so
 * an overlay whose trigger sits in an open dialog renders into that dialog's own layer, registered
 * by the `dialog` modifier. `Woven::LayerHost` registers the body-level `wu-layer` element; without
 * it, as in rendering tests, a fallback `div.wu-layer` is appended to the body on first use and
 * removed when the service is destroyed.
 *
 * @method register (element) - Sets the body-level host; called by `Woven::LayerHost` on insert
 * @method unregister (element) - Clears the host when it is this element; called by `Woven::LayerHost` on destroy
 * @method registerDialogLayer (dialog, element) - Maps an open dialog to its own layer element
 * @method unregisterDialogLayer (dialog) - Forgets the dialog's layer
 * @method elementFor (trigger) => HTMLElement - The connected layer of the nearest open dialog holding the trigger, else `element`
 * @state element - The registered body-level host, else the fallback element
 * @state host - Tracked registered host element, or null
 * @example js
 *   get layerElement() {
 *     return this.layer.elementFor(this.triggerElement);
 *   }
 * @example hbs
 *   {{#in-element this.layerElement insertBefore=null}}
 *     <div class="wu-popover">...</div>
 *   {{/in-element}}
 * @since 1.0.0
 */
export default class LayerService extends Service {
  @tracked host = null;

  // Weak keys, so a dialog removed without unregistering is not kept alive.
  dialogLayers = new WeakMap();

  register(element) {
    this.host = element;
  }

  unregister(element) {
    if (this.host === element) {
      this.host = null;
    }
  }

  // Called by Woven::Modal, Woven::ConfirmModal and Woven::Drawer for their own layer.
  registerDialogLayer(dialog, element) {
    this.dialogLayers.set(dialog, element);
  }

  unregisterDialogLayer(dialog) {
    this.dialogLayers.delete(dialog);
  }

  // The body-level layer.
  get element() {
    return this.host ?? fallbackElement();
  }

  elementFor(trigger) {
    const dialog = trigger?.closest?.('dialog[open]');
    const layer = dialog ? this.dialogLayers.get(dialog) : null;
    return layer?.isConnected ? layer : this.element;
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.dialogLayers = new WeakMap();
    fallback?.remove();
    fallback = null;
  }
}
