import Component from '@glimmer/component';
import { action } from '@ember/object';
import { VARIANTS } from './-constants.js';
import { on } from '@ember/modifier';

// icon, showIcon, inline and banner have no CSS kit equivalent; the kit draws its own marker.
/**
 * @component Woven::Alert
 * Shows a message box with an optional title, description, action row and dismiss button.
 *
 * Carries `role="alert"`; pass `role="status"` for a message that should not interrupt. The kit
 * draws the role marker; `@closable` adds the dismiss button as the last child, and the caller
 * hides the alert in `@onClose`, the component does not.
 *
 * @renders wu-alert, wu-alert-title, wu-alert-actions, wu-alert-close
 * @arg variant {brand | success | warning | danger | info} - Kit role modifier of the same name; secondary and unknown values render the neutral alert
 * @arg title {string} - Bold first line in `wu-alert-title`; ignored when a default block is given
 * @arg description {string} - Paragraph under the title; ignored when a default block is given
 * @arg closable {boolean} [false] - Renders the `wu-alert-close` button, labeled "Dismiss alert"
 * @callback onClose (event) - Called when the dismiss button is clicked
 * @block default - Custom content; replaces `@title` and `@description`
 * @block actions - Buttons in the `wu-alert-actions` row under the content
 * @attribute ...attributes - Lands on the `wu-alert` element; a `role` passed here overrides `alert`
 * @example hbs
 *   <Woven::Alert @variant="success" @title="Rent collected" @description="$42,000 was collected this week." />
 * @example hbs
 *   <Woven::Alert @variant="danger" @title="Maintenance overdue" @closable={{true}} @onClose={{this.dismissAlert}} />
 * @example hbs
 *   <Woven::Alert @variant="warning" @title="Check bounced">
 *     <:actions>
 *       <Woven::Button @size="sm" @text="Contact tenant" />
 *     </:actions>
 *   </Woven::Alert>
 * @since 1.0.0
 */
export default class WovenAlertComponent extends Component {
  <template>
    {{! The kit draws the marker shape; the close button stays the last child. }}
    <div class={{this.classes}} role="alert" data-test-wu-alert ...attributes>
      {{#if (has-block)}}
        {{yield}}
      {{else}}
        {{#if @title}}
          <strong class="wu-alert-title" data-test-wu-alert-title>{{@title}}</strong>
        {{/if}}
        {{#if @description}}
          <p data-test-wu-alert-description>{{@description}}</p>
        {{/if}}
      {{/if}}

      {{#if (has-block "actions")}}
        <div class="wu-alert-actions" data-test-wu-alert-actions>
          {{yield to="actions"}}
        </div>
      {{/if}}

      {{#if @closable}}
        <button
          type="button"
          class="wu-alert-close"
          aria-label="Dismiss alert"
          data-test-wu-alert-close
          {{on "click" this.handleClose}}
        ></button>
      {{/if}}
    </div>
  </template>

  get classes() {
    return VARIANTS.includes(this.args.variant) ? `wu-alert ${this.args.variant}` : 'wu-alert';
  }

  @action
  handleClose(event) {
    this.args.onClose?.(event);
  }
}
