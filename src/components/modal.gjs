import { guidFor } from '@ember/object/internals';
import WovenDialogBaseComponent from './-dialog-base.js';
import { on } from '@ember/modifier';
import { or } from 'ember-truth-helpers';
import dialogModifier from '../modifiers/dialog.js';
import Text from './text.gjs';

// md is the kit default width; xl folds into lg, the widest kit size.
const SIZE_CLASS = { sm: 'sm', lg: 'lg', xl: 'lg', full: 'full' };

/**
 * @component Woven::Modal
 * Shows a modal dialog with a header, a body and an optional footer.
 *
 * Renders a native `dialog` opened with `showModal()` only while `@open` is true; nothing is in the
 * DOM otherwise. The caller owns the open state: the close button, a backdrop click and Escape call
 * `@onClose`, and the caller sets `@open` to false. Focus is trapped inside and returns to the
 * trigger on close. Menus and tooltips opened inside the dialog render on its own `wu-layer`.
 *
 * @renders wu-modal, wu-modal-header, wu-modal-title, wu-modal-close, wu-modal-body, wu-modal-footer
 * @arg open {boolean} [false] - Renders the dialog and opens it while true
 * @arg title {string} - Header title in `wu-modal-title` (an `h2`) and the dialog's accessible name
 * @arg subtitle {string} - Muted line under the title; needs `@title`
 * @arg size {sm | md | lg | xl | full} [md] - Kit width modifier; md adds no modifier, xl renders `lg`, unknown values render the default width
 * @arg animated {boolean} [true] - Kit `animated` modifier; pass false to open without motion
 * @arg showClose {boolean} [true] - Pass false to hide the header close button; only applies to the `@title` header
 * @arg closeOnBackdrop {boolean} [true] - Pass false to ignore a click outside the dialog
 * @arg closeOnEsc {boolean} [true] - Pass false to ignore Escape
 * @arg bodyLabel {string} - Names a scrolling body with no focusable control: the body gets `role="region"`, `tabindex="0"` and this `aria-label`, so keyboard users can focus and scroll it
 * @callback onClose () - Close requested by the close button, the backdrop or Escape; set `@open` to false in response
 * @block header - Content of `wu-modal-header`; replaces the title, subtitle and close button; yields the title id to put on your heading
 * @block body - Content of `wu-modal-body`; wins over the default block
 * @block default - Body content when no `body` block is given
 * @block footer - Action row in `wu-modal-footer`; rendered only when given
 * @attribute ...attributes - Lands on the `dialog` element
 * @state aria-labelledby - Set on the dialog to the title id when `@title` or a `header` block is given
 * @example hbs
 *   <Woven::Modal @open={{this.open}} @title="Cancel lease?" @subtitle="Unit 1204" @onClose={{this.close}}>
 *     <:body>The tenant is notified by email.</:body>
 *     <:footer><Woven::Button @variant="danger" @text="Cancel lease" @onClick={{this.confirm}} /></:footer>
 *   </Woven::Modal>
 * @example hbs
 *   <Woven::Modal @open={{this.open}} @title="Backdrop click ignored" @closeOnBackdrop={{false}} @onClose={{this.close}}>
 *     <Woven::Text @text="Escape or the close button still close it." />
 *   </Woven::Modal>
 * @example hbs
 *   <Woven::Modal @open={{this.open}} @onClose={{this.close}}>
 *     <:header as |titleId|>
 *       <h2 id={{titleId}} class="wu-modal-title">Custom header</h2>
 *     </:header>
 *     <:body>The heading above carries the yielded id.</:body>
 *   </Woven::Modal>
 * @since 1.0.0
 */
export default class WovenModalComponent extends WovenDialogBaseComponent {
  <template>
    {{#if @open}}
      <dialog
        class={{this.modalClasses}}
        aria-labelledby={{if (or (has-block "header") @title) this.titleId}}
        data-test-wu-modal
        {{dialogModifier
          true
          onClose=this.onClose
          closeOnEsc=@closeOnEsc
          closeOnBackdrop=this.closeOnBackdrop
        }}
        ...attributes
      >
        {{#if (has-block "header")}}
          <header class="wu-modal-header">
            {{yield this.titleId to="header"}}
          </header>
        {{else if @title}}
          <header class="wu-modal-header">
            <div class="flex col gap-1 min-w-0">
              <h2 id={{this.titleId}} class="wu-modal-title" data-test-wu-modal-title>
                {{@title}}
              </h2>
              {{#if @subtitle}}
                <Text
                  @text={{@subtitle}}
                  @size="sm"
                  @muted={{true}}
                  data-test-wu-modal-subtitle
                />
              {{/if}}
            </div>
            {{#if this.showClose}}
              <button
                type="button"
                class="wu-modal-close"
                aria-label="Close"
                data-test-wu-modal-close
                {{on "click" this.onClose}}
              ></button>
            {{/if}}
          </header>
        {{/if}}

        <div
          class="wu-modal-body"
          role={{if @bodyLabel "region"}}
          tabindex={{if @bodyLabel "0"}}
          aria-label={{@bodyLabel}}
          data-test-wu-modal-body
        >
          {{#if (has-block "body")}}
            {{yield to="body"}}
          {{else}}
            {{yield}}
          {{/if}}
        </div>

        {{#if (has-block "footer")}}
          <footer class="wu-modal-footer" data-test-wu-modal-footer>
            {{yield to="footer"}}
          </footer>
        {{/if}}

        {{! Menus and tooltips opened inside the dialog render here; outside it they would be inert. }}
        <div class="wu-layer"></div>
      </dialog>
    {{/if}}
  </template>

  titleId = `wu-modal-title-${guidFor(this)}`;

  get showClose() {
    return this.args.showClose !== false;
  }

  get modalClasses() {
    const parts = ['wu-modal'];
    const size = SIZE_CLASS[this.args.size];
    if (size) {
      parts.push(size);
    }
    if (this.animated) {
      parts.push('animated');
    }
    return parts.join(' ');
  }
}
