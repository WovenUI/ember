import Component from '@glimmer/component';
import { action } from '@ember/object';
import { TAG_MODIFIERS } from './-constants.js';
import { on } from '@ember/modifier';

/**
 * @component Woven::Tag
 * Labels an item with a short category, optionally removable.
 *
 * Renders the kit `wu-tag` as a `span`. With `@closable` it adds the kit `wu-tag-remove` button,
 * named "Remove" plus `@text` (or "Remove tag" without it) unless `@removeLabel` is passed. The
 * component never hides itself; the caller removes the tag from `@onClose`. A checkable chip is a
 * plain `button.wu-tag` with `aria-pressed`, written as markup.
 *
 * @renders wu-tag, wu-tag-remove
 * @arg variant {brand | secondary | success | warning | danger | info} - Role modifier of the same name; secondary renders the kit `gray` hue; unknown values render the neutral tag
 * @arg text {string} - Label when no block is given; also names the remove button
 * @arg closable {boolean} [false] - Renders the kit `wu-tag-remove` button after the label
 * @arg disabled {boolean} [false] - Disables the remove button and blocks `@onClose`; the tag keeps its look
 * @arg removeLabel {string} - `aria-label` of the remove button; pass it with a block label
 * @callback onClose (event) - Remove button clicked while the tag is not disabled
 * @block default - Label content; replaces `@text`
 * @attribute ...attributes - Lands on the `wu-tag` span
 * @example hbs
 *   <Woven::Tag @variant="success" @text="Verified" />
 * @example hbs
 *   <Woven::Tag @variant="info" @closable={{true}} @text="Closable" @onClose={{fn this.noteClose "Closable"}} />
 * @example hbs
 *   <Woven::Tag @variant="brand">
 *     <Woven::Icon @icon="car" /> Parking
 *   </Woven::Tag>
 * @since 1.0.0
 */
export default class WovenTagComponent extends Component {
  <template>
    <span class={{this.classes}} data-test-wu-tag ...attributes>
      {{#if (has-block)}}{{yield}}{{else}}{{@text}}{{/if}}

      {{#if @closable}}
        <button
          type="button"
          class="wu-tag-remove"
          aria-label={{this.removeLabel}}
          disabled={{@disabled}}
          data-test-wu-tag-remove
          {{on "click" this.handleClose}}
        ></button>
      {{/if}}
    </span>
  </template>

  get classes() {
    const modifier = TAG_MODIFIERS[this.args.variant];
    return modifier ? `wu-tag ${modifier}` : 'wu-tag';
  }

  // Names the tag, so a row of remove buttons is told apart; block form passes @removeLabel.
  get removeLabel() {
    if (this.args.removeLabel) return this.args.removeLabel;
    return this.args.text ? `Remove ${this.args.text}` : 'Remove tag';
  }

  @action
  handleClose(event) {
    if (this.args.disabled) {
      /* istanbul ignore next: the remove button is natively disabled with @disabled */
      return;
    }
    this.args.onClose?.(event);
  }
}
