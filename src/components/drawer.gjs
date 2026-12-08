import { action } from '@ember/object';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { isDestroyed, registerDestructor } from '@ember/destroyable';
import { next } from '@ember/runloop';
import WovenDialogBaseComponent from './-dialog-base.js';
import { on } from '@ember/modifier';
import { or } from 'ember-truth-helpers';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import dialogModifier from '../modifiers/dialog.js';
import dialogTransition from '../modifiers/dialog-transition.js';

// Kit docks: inline end (default), inline start, bottom; top maps to bottom.
const PLACEMENT_CLASS = { start: 'inline-start', bottom: 'bottom', top: 'bottom' };
// No @size means the wide kit drawer; md is the kit default width.
const SIZE_CLASS = { sm: 'sm', md: null, lg: 'lg' };

/**
 * @component Woven::Drawer
 * Slides a modal panel in from an edge of the screen for filters, edit forms and previews.
 *
 * Renders a native `dialog` opened with `showModal()`, so focus is trapped, the page behind is
 * inert and body scroll is locked. The caller owns the open state: the close button, the backdrop
 * and Escape call `@onClose`, and the caller sets `@open` to false. The drawer stays mounted
 * through its leave transition, then calls `@onClosed`. Menus and tooltips opened inside it render
 * into its own `wu-layer` element (an Ember kit class from `styles/layer.scss`), since content
 * outside a modal dialog is inert.
 *
 * @renders wu-drawer, wu-drawer-header, wu-drawer-title, wu-drawer-close, wu-drawer-body, wu-drawer-footer
 * @arg open {boolean} [false] - Open flag; the drawer stays mounted through its leave transition after this turns false
 * @arg title {string} - Header title (`h2`) and the accessible name of the dialog; also renders the close button
 * @arg placement {start | end | bottom | top} [end] - Edge the drawer docks to: start adds kit `inline-start`, bottom adds kit `bottom`, top renders bottom, end and unknown values add no modifier. Logical, so start is the right edge under `dir="rtl"`
 * @arg size {sm | md | lg} [lg] - Side drawer width: kit `sm`, no modifier for md, kit `lg`; omitted or unknown renders lg
 * @arg animated {boolean} [true] - Kit `animated` modifier: slides in and out when the user allows motion; false opens without motion
 * @arg closeOnBackdrop {boolean} [true] - Set false to ignore clicks outside the drawer
 * @arg closeOnEsc {boolean} [true] - Set false to ignore Escape
 * @arg bodyLabel {string} - Names a scrolling body with no focusable control: the body gets `role="region"`, `tabindex="0"` and this `aria-label`, so keyboard users can focus and scroll it
 * @callback onClose () - Close requested by the close button, the backdrop or Escape; the caller sets `@open` to false
 * @callback onClosed () - After the leave transition has finished, or on teardown while still mounted; reset form state here so it does not flash during the slide out
 * @block header - Content of `wu-drawer-header`; replaces the title and close button. Yields the title id for `aria-labelledby`
 * @block body - Body content in `wu-drawer-body`; wins over the default block
 * @block default - Body content when no `body` block is given
 * @block footer - Action row in `wu-drawer-footer`
 * @attribute ...attributes - Lands on the `dialog`
 * @state aria-labelledby - The title id on the `dialog` while a `header` block or `@title` is given
 * @example hbs
 *   <Woven::Drawer @open={{this.open}} @title="Unit filters" @placement="start" @onClose={{this.close}}>...</Woven::Drawer>
 * @example hbs
 *   <Woven::Drawer @open={{this.drawerOpen}} @title="Unit filters" @size="md" @onClose={{this.close}} @onClosed={{this.afterClosed}}>
 *     <:body>
 *       <Woven::Field @label="Area">
 *         <Woven::Dropdown @options={{this.areaOptions}} @value={{this.area}} @onSelect={{this.pickArea}} @align="start" />
 *       </Woven::Field>
 *     </:body>
 *     <:footer>
 *       <Woven::Button @text="Close" @onClick={{this.close}} />
 *     </:footer>
 *   </Woven::Drawer>
 * @example hbs
 *   <Woven::Drawer @open={{this.open}} @onClose={{this.close}}>
 *     <:header as |titleId|>
 *       <h2 id={{titleId}} class="wu-drawer-title">Custom header</h2>
 *       <Woven::Tag @variant="info" @text="3 filters" />
 *     </:header>
 *     <:body>...</:body>
 *   </Woven::Drawer>
 * @since 1.0.0
 */
export default class WovenDrawerComponent extends WovenDialogBaseComponent {
  <template>
    {{! Always rendered, so the drawer stays mounted through its leave transition. }}
    <span
      hidden
      {{dialogTransition
        @open
        onOpen=this.onOpen
        onVisible=this.onVisible
        onHide=this.onHide
        onHidden=this.onHidden
        durationFrom=this.getDialogElement
      }}
    ></span>
    {{#if this.isMounted}}
      <dialog
        class={{this.drawerClasses}}
        aria-labelledby={{if (or (has-block "header") @title) this.titleId}}
        data-test-wu-drawer
        {{didInsert this.registerDialog}}
        {{dialogModifier
          this.isVisible
          onClose=this.onClose
          closeOnEsc=@closeOnEsc
          closeOnBackdrop=this.closeOnBackdrop
        }}
        ...attributes
      >
        {{#if (has-block "header")}}
          <header class="wu-drawer-header">
            {{yield this.titleId to="header"}}
          </header>
        {{else if @title}}
          <header class="wu-drawer-header">
            <h2 id={{this.titleId}} class="wu-drawer-title" data-test-wu-drawer-title>
              {{@title}}
            </h2>
            <button
              type="button"
              class="wu-drawer-close"
              aria-label="Close"
              data-test-wu-drawer-close
              {{on "click" this.onClose}}
            ></button>
          </header>
        {{/if}}

        <div
          class="wu-drawer-body"
          role={{if @bodyLabel "region"}}
          tabindex={{if @bodyLabel "0"}}
          aria-label={{@bodyLabel}}
          data-test-wu-drawer-body
        >
          {{#if (has-block "body")}}
            {{yield to="body"}}
          {{else}}
            {{yield}}
          {{/if}}
        </div>

        {{#if (has-block "footer")}}
          <footer class="wu-drawer-footer" data-test-wu-drawer-footer>
            {{yield to="footer"}}
          </footer>
        {{/if}}

        {{! Menus and tooltips opened inside the dialog render here; outside it they would be inert. }}
        <div class="wu-layer"></div>
      </dialog>
    {{/if}}
  </template>

  titleId = `wu-drawer-title-${guidFor(this)}`;

  @tracked isMounted = false;
  @tracked isVisible = false;

  dialogElement = null;

  constructor() {
    super(...arguments);
    this.isMounted = Boolean(this.args.open);
    this.isVisible = Boolean(this.args.open);
    // Torn down before the leave timer fires, so resolve the close here. Queued,
    // because the consumer's reset must not run inside the destroying render.
    registerDestructor(this, () => {
      if (!this.isMounted) return;
      const onClosed = this.args.onClosed;
      // ember-lifeline cannot schedule on an object being destroyed, so plain `next`.
      // eslint-disable-next-line ember/no-runloop
      if (onClosed) next(() => onClosed());
    });
  }

  get drawerClasses() {
    const parts = ['wu-drawer'];
    const placement = PLACEMENT_CLASS[this.args.placement];
    if (placement) {
      parts.push(placement);
    }
    const size = Object.hasOwn(SIZE_CLASS, this.args.size)
      ? SIZE_CLASS[this.args.size]
      : 'lg';
    if (size) {
      parts.push(size);
    }
    if (this.animated) {
      parts.push('animated');
    }
    return parts.join(' ');
  }

  @action
  registerDialog(element) {
    this.dialogElement = element;
  }

  @action
  getDialogElement() {
    return this.dialogElement;
  }

  // Mounted while open or still animating out; visible drives showModal() and close().
  @action
  onOpen() {
    if (isDestroyed(this)) return;
    this.isMounted = true;
  }

  @action
  onVisible() {
    if (isDestroyed(this)) return;
    this.isVisible = true;
  }

  @action
  onHide() {
    if (isDestroyed(this)) return;
    this.isVisible = false;
  }

  @action
  onHidden() {
    if (isDestroyed(this)) return;
    const wasMounted = this.isMounted;
    this.isMounted = false;
    // Pages clear their form state here, so it does not flash during the slide out.
    if (wasMounted) this.args.onClosed?.();
  }
}
