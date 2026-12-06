import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import willDestroy from '@ember/render-modifiers/modifiers/will-destroy';

// Mounted once in application.hbs: the body-level layer for overlays outside any open dialog.
/**
 * @component Woven::LayerHost
 * Mounts the body-level layer that hosts dropdown menus, popovers and tooltips.
 *
 * Mount it once in `application.hbs`, after the routed content. It renders an empty `div` with
 * the `wu-layer` class (an Ember kit class from `styles/layer.scss`: a zero-size fixed element at
 * the modal z-index) and registers it with the `layer` service, so anchored overlays escape
 * overflow clipping. Overlays whose trigger sits in an open dialog render into that dialog's own
 * layer instead. Without the host, the service falls back to a `div` it adds to `body`.
 *
 * @attribute ...attributes - Lands on the `wu-layer` element
 * @example hbs
 *   <Woven::ToastRegion />
 *   <Woven::LayerHost />
 *   <Woven::TooltipHost />
 *   <Woven::DialogHost />
 * @example js
 *   // A custom overlay renders into the layer nearest its trigger
 *   @service layer;
 *   get overlayHost() {
 *     return this.layer.elementFor(this.triggerElement);
 *   }
 * @since 1.0.0
 */
export default class WovenLayerHostComponent extends Component {
  <template>
    <div
      class="wu-layer"
      data-test-wu-layer
      {{didInsert this.register}}
      {{willDestroy this.unregister}}
      ...attributes
    ></div>
  </template>

  @service layer;

  @action
  register(element) {
    this.layer.register(element);
  }

  @action
  unregister(element) {
    this.layer.unregister(element);
  }
}
