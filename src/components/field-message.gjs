import Component from '@glimmer/component';

const TONES = Object.freeze({
  error: 'error',
  warning: 'warning',
  success: 'success',
});

/**
 * @component Woven::FieldMessage
 * Renders the message line shared by `Woven::Field` and `Woven::FieldGroup`.
 *
 * Renders one `p` as a direct child of the wrapper, so the kit `reserve-space` field reserves its line,
 * and the id of the message joins the wrapper's `aria-describedby`. `@status` sets the tone: error
 * gives the kit `error` message with `@errorId`, any other status keeps `@hintId`. Renders nothing
 * without `@hint`, and takes no attributes.
 *
 * @renders wu-field-message
 * @arg hint {string} - Message text: a hint, or the error while `@status` is error
 * @arg status {error | warning | success} - Tone: kit `error`, `warning`, `success`
 * @arg hintId {string} - Id of the message while the status is not error, listed by the parent in `aria-describedby`
 * @arg errorId {string} - Id of the message while the status is error, listed by the parent in `aria-describedby`
 * @example hbs
 *   <Woven::FieldMessage @hint={{@hint}} @status={{this.status}} @hintId={{this.hintId}} @errorId={{this.errorId}} />
 * @example hbs
 *   <Woven::FieldMessage @hint="Saved." @status="success" @hintId="rent-hint" />
 * @since 1.0.0
 */
export default class WovenFieldMessageComponent extends Component {
  <template>
    {{#if @hint}}
      {{#if this.isError}}
        <p class="wu-field-message error" id={{@errorId}} data-test-wu-field-error>{{@hint}}</p>
      {{else}}
        <p class={{this.classes}} id={{@hintId}} data-test-wu-field-hint>{{@hint}}</p>
      {{/if}}
    {{/if}}
  </template>

  get isError() {
    return this.args.status === 'error';
  }

  get classes() {
    return ['wu-field-message', TONES[this.args.status]]
      .filter(Boolean)
      .join(' ');
  }
}
