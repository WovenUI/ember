import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { hash } from '@ember/helper';
import { not, or } from 'ember-truth-helpers';
import Icon from './icon.gjs';

/**
 * @component Woven::TableSection
 * Frames a table with a heading row: title and meta on the start side, actions and the table options on the end side.
 *
 * Renders a `section` laid out with core utilities (`flex col gap-3`). The heading row carries the
 * Ember kit class `wu-table-section-head` and ends with the `wu-table-section-options` host, both
 * styled in `styles/table-section.scss`; the kit has no table section part. The body block is
 * yielded `optionsTarget`, the host element, for `Woven::DataTable @optionsTarget` to render its
 * Options trigger into. With no title, meta or actions the heading row stays hidden until a table
 * renders into the host.
 *
 * @arg title {string} - Heading text in an `h2` on the start side
 * @arg icon {string} - Phosphor icon name drawn before the title through `Woven::Icon`; needs `@title`
 * @block meta - Content beside the title, before the end group
 * @block actions - Controls on the end side, before the options host
 * @block body - The table; yields a hash with `optionsTarget`, the options host element, null until inserted
 * @attribute ...attributes - Lands on the `section` element
 * @state is-bare - Class on the heading row with no title, meta or actions; the row shows only once the options host has content
 * @example hbs
 *   <Woven::TableSection @title="History" @icon="clock">
 *     <:actions><Woven::Button @size="sm" @text="Add" /></:actions>
 *     <:body><Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} /></:body>
 *   </Woven::TableSection>
 * @example hbs
 *   <Woven::TableSection @title="Prices">
 *     <:meta><Woven::Badge @variant="success" @text="Healthy" /></:meta>
 *     <:body><Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} /></:body>
 *   </Woven::TableSection>
 * @example hbs
 *   <Woven::TableSection>
 *     <:body as |section|>
 *       <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @optionsTarget={{section.optionsTarget}} />
 *     </:body>
 *   </Woven::TableSection>
 * @since 1.0.0
 */
export default class WovenTableSectionComponent extends Component {
  <template>
    <section class="flex col gap-3" data-test-wu-table-section ...attributes>
      <div
        class="flex between x-center gap-3 wrap wu-table-section-head
          {{if
            (not (or @title (has-block 'meta') (has-block 'actions')))
            'is-bare'
          }}"
        data-test-wu-table-section-head
      >
        {{#if (or @title (has-block "meta"))}}
          <div class="flex x-center gap-2 wrap" data-test-wu-table-section-start>
            {{#if @title}}
              <h2 class="text-md font-bold" data-test-wu-table-section-title>
                {{#if @icon}}
                  <Icon @icon={{@icon}} aria-hidden="true" />
                {{/if}}
                {{@title}}
              </h2>
            {{/if}}
            {{yield to="meta"}}
          </div>
        {{/if}}
        <div
          class="flex x-center gap-3 wrap ms-auto"
          data-test-wu-table-section-end
        >
          {{yield to="actions"}}
          <div
            class="wu-table-section-options"
            data-test-wu-table-section-options
            {{this.registerOptionsHost}}
          ></div>
        </div>
      </div>

      {{yield (hash optionsTarget=this.optionsHost) to="body"}}
    </section>
  </template>

  @tracked optionsHost = null;

  // The body's table renders its Options trigger into this element.
  registerOptionsHost = modifier((element) => {
    this.optionsHost = element;
    return () => {
      if (this.optionsHost === element) this.optionsHost = null;
    };
  });
}
