import Component from '@glimmer/component';

// The CSS kit input group has no sizes: size the inner controls, and the addons stretch to the row.
/**
 * @component Woven::InputGroup
 * Joins a control with text addons before or after it, such as a currency or a URL scheme.
 *
 * The kit input group has no sizes: size the inner control, and the addons stretch to the row.
 *
 * @renders wu-input-group, wu-input-group-text
 * @arg prepend {string} - `wu-input-group-text` addon before the control
 * @arg append {string} - `wu-input-group-text` addon after the control
 * @block default - The control, usually a `Woven::Input`
 * @attribute ...attributes - Lands on the `wu-input-group` element
 * @example hbs
 *   <Woven::InputGroup @prepend="https://">
 *     <Woven::Input @placeholder="your-domain.com" />
 *   </Woven::InputGroup>
 * @example hbs
 *   <Woven::InputGroup @prepend="$" @append=".00">
 *     <Woven::Input @size="sm" @value={{this.rent}} @onInput={{this.updateRent}} />
 *   </Woven::InputGroup>
 * @since 1.0.0
 */
export default class WovenInputGroupComponent extends Component {
  <template>
    <div class="wu-input-group" data-test-wu-input-group ...attributes>
      {{#if this.hasPrepend}}
        <span class="wu-input-group-text" data-test-wu-input-group-prepend>
          {{@prepend}}
        </span>
      {{/if}}

      {{yield}}

      {{#if this.hasAppend}}
        <span class="wu-input-group-text" data-test-wu-input-group-append>
          {{@append}}
        </span>
      {{/if}}
    </div>
  </template>

  get hasPrepend() {
    return Boolean(this.args.prepend);
  }

  get hasAppend() {
    return Boolean(this.args.append);
  }
}
