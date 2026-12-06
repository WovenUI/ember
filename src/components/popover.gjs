import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import willDestroy from '@ember/render-modifiers/modifiers/will-destroy';
import anchor from '../modifiers/anchor.js';

const PLACEMENTS = ['top', 'bottom', 'start', 'end'];
const TRIGGER_FOCUSABLE = 'input, button, [tabindex]';
const TABBABLE = [
  'a[href]',
  'button:not([disabled])',
  'input:not([disabled]):not([type="hidden"])',
  'select:not([disabled])',
  'textarea:not([disabled])',
  '[tabindex]:not([tabindex="-1"])',
].join(', ');

function tabbables(root) {
  return Array.from(root.querySelectorAll(TABBABLE)).filter(
    (el) => el.getClientRects().length > 0,
  );
}

/**
 * @component Woven::Popover
 * Opens a small non-modal panel anchored to a trigger, with an optional title and action row.
 *
 * The panel mounts only while open, on the nearest `wu-layer`, so no ancestor clips it. It is
 * placed by the anchor modifier and flips to the opposite side when it does not fit; start and end
 * move below or above the trigger when neither side fits, so the panel never covers it. Escape, a
 * click outside, or the trigger scrolling out of view closes it; closing from inside the panel
 * returns focus to the trigger. Without `@open` the popover keeps its own state.
 *
 * Keyboard order follows a native popover: opening leaves focus on the trigger, Tab from the
 * trigger enters the panel (its first control, else the panel itself), Shift+Tab from the start of
 * the panel returns to the trigger, and Tab past its end moves on to the control after the trigger.
 *
 * @renders wu-popover, wu-popover-title, wu-popover-actions
 * @arg title {string} - Heading in `wu-popover-title`, an `h3`; also labels the panel
 * @arg placement {top | bottom | start | end} [bottom] - Preferred side, logical; unknown values render bottom
 * @arg align {end} - Aligns the panel to the trigger's end edge; any other value centers it
 * @arg open {boolean} - Controlled open state; omit for uncontrolled mode
 * @callback onToggle (true) - Controlled mode only: the trigger asked to open; set `@open` in response
 * @callback onClose () - The popover closed, by the trigger, Escape, a click outside or the trigger leaving the viewport
 * @block trigger - The control that opens the popover; yields `toggle` and `isOpen`
 * @block body - Panel content
 * @block footer - Action row in `wu-popover-actions`; rendered only when given
 * @attribute ...attributes - Lands on the wrapper around the trigger, not on the panel
 * @state role - `dialog` on the panel, which is a `popover="manual"` element
 * @state tabindex - `-1` on the panel, so Tab can focus a panel with no controls
 * @state aria-labelledby - Set on the panel to the title id when `@title` is given
 * @example hbs
 *   <Woven::Popover @title="Details">
 *     <:trigger as |toggle isOpen|>
 *       <Woven::Button @text="Open" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
 *     </:trigger>
 *     <:body>The popover keeps its own open state.</:body>
 *   </Woven::Popover>
 * @example hbs
 *   <Woven::Popover @title="Quick actions" @open={{this.open}} @onToggle={{this.setOpen}} @onClose={{this.close}}>
 *     <:trigger as |toggle|><Woven::Button @text="Unit actions" @onClick={{toggle}} /></:trigger>
 *     <:body>Edit, duplicate, or archive this unit.</:body>
 *     <:footer><Woven::Button @size="sm" @text="Archive" @onClick={{this.archive}} /></:footer>
 *   </Woven::Popover>
 * @example hbs
 *   <Woven::Popover @placement="bottom" @align="end">
 *     <:trigger as |toggle|><Woven::Button @icon="dots-three" @shape="square" aria-label="More" @onClick={{toggle}} /></:trigger>
 *     <:body>Aligned to the trigger's end edge.</:body>
 *   </Woven::Popover>
 * @since 1.0.0
 */
export default class WovenPopoverComponent extends Component {
  <template>
    <div
      class="relative inline-block"
      data-test-wu-popover
      {{didInsert this.registerRoot}}
      {{on "keydown" this.onKeydown}}
      ...attributes
    >
      {{yield this.toggle this.isOpen to="trigger"}}

      {{! Hosted on the nearest .wu-layer so no ancestor can clip it; mounted only while open. }}
      {{#if this.isOpen}}
        {{#in-element this.layerElement insertBefore=null}}
          <div
            class="wu-popover"
            role="dialog"
            popover="manual"
            tabindex="-1"
            aria-labelledby={{if @title this.titleId}}
            data-test-wu-popover-content
            {{didInsert this.registerPanel}}
            {{willDestroy this.forgetPanel}}
            {{on "keydown" this.onKeydown}}
            {{anchor
              this.rootElement
              placement=this.anchorPlacement
              align=this.anchorAlign
              gap=8
              onDismiss=this.close
            }}
          >
            {{#if @title}}
              <h3
                id={{this.titleId}}
                class="wu-popover-title"
                data-test-wu-popover-title
              >
                {{@title}}
              </h3>
            {{/if}}

            <div data-test-wu-popover-body>
              {{yield to="body"}}
            </div>

            {{#if (has-block "footer")}}
              <div class="wu-popover-actions" data-test-wu-popover-footer>
                {{yield to="footer"}}
              </div>
            {{/if}}
          </div>
        {{/in-element}}
      {{/if}}
    </div>
  </template>

  @service layer;

  @tracked internalOpen = false;

  titleId = `wu-popover-title-${guidFor(this)}`;

  rootElement = null;
  panelElement = null;
  clickOutsideHandler = null;

  get isOpen() {
    return this.args.open !== undefined ? this.args.open : this.internalOpen;
  }

  constructor() {
    super(...arguments);
    this.clickOutsideHandler = (event) => {
      if (
        this.isOpen &&
        this.rootElement &&
        !this.rootElement.contains(event.target) &&
        !this.panelElement?.contains(event.target)
      ) {
        this.close();
      }
    };
    document.addEventListener('click', this.clickOutsideHandler, true);
    registerDestructor(this, () => {
      document.removeEventListener('click', this.clickOutsideHandler, true);
      this.clickOutsideHandler = null;
    });
  }

  get layerElement() {
    return this.layer.elementFor(this.rootElement);
  }

  get placement() {
    return PLACEMENTS.includes(this.args.placement)
      ? this.args.placement
      : 'bottom';
  }

  get anchorPlacement() {
    return this.placement;
  }

  get anchorAlign() {
    return this.args.align === 'end' ? 'end' : 'center';
  }

  @action
  registerRoot(element) {
    this.rootElement = element;
  }

  @action
  registerPanel(element) {
    this.panelElement = element;
    // Shown before the anchor measures it; kit open styles key on :popover-open.
    element.showPopover?.();
  }

  @action
  forgetPanel(element) {
    if (this.panelElement === element) {
      this.panelElement = null;
    }
  }

  // Controlled mode: caller owns state, so report via @onToggle, not internalOpen.
  @action
  toggle() {
    if (this.isOpen) {
      this.close();
      return;
    }
    if (this.args.open !== undefined) {
      this.args.onToggle?.(true);
      return;
    }
    this.internalOpen = true;
  }

  @action
  close() {
    const active = document.activeElement;
    if (active && this.panelElement?.contains(active)) {
      this.rootElement?.querySelector(TRIGGER_FOCUSABLE)?.focus();
    }
    this.internalOpen = false;
    this.args.onClose?.();
  }

  @action
  onKeydown(event) {
    if (event.key === 'Tab' && this.isOpen && this.panelElement) {
      this.moveTab(event);
      return;
    }
    if (event.key === 'Escape' && this.isOpen) {
      // Canceled too, so an open dialog underneath gets no close request.
      event.preventDefault();
      event.stopPropagation();
      this.close();
    }
  }

  // The panel sits at the end of the layer, so Tab order is bridged by hand, as a native popover does.
  moveTab(event) {
    const panel = this.panelElement;
    const root = this.rootElement;
    const own = tabbables(root);
    const trigger = own[own.length - 1];
    const items = tabbables(panel);
    const active = document.activeElement;
    let target = null;
    if (!panel.contains(event.target)) {
      if (!event.shiftKey && event.target === trigger) target = items[0] || panel;
    } else if (event.shiftKey) {
      if (active === panel || active === items[0]) target = trigger;
    } else if (active === panel || active === items[items.length - 1]) {
      target = tabbables(document.body).find(
        (el) =>
          !panel.contains(el) &&
          !root.contains(el) &&
          root.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING,
      );
    }
    if (target) {
      event.preventDefault();
      target.focus();
    }
  }
}
