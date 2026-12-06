import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { hash } from '@ember/helper';
import { and, not } from 'ember-truth-helpers';
import PageHeader from './page-header.gjs';
import Pagination from './pagination.gjs';

/**
 * @component Woven::ListPage
 * Lays out a record list page: header, optional summary and switcher, toolbar, body and footer.
 *
 * Renders a `Woven::PageHeader` from `@title` and `@subtitle`, with the `action` block in its
 * actions slot, then each region in a column. The toolbar row is `wu-list-page-toolbar` and its
 * trailing group `wu-list-page-toolbar-end` (Ember kit classes from `styles/list-page.scss`); the
 * end group ends with an element the body's table renders its Options trigger into, passed to the
 * `body` block as `optionsTarget`. The `footer` block receives a `Pager`, a `Woven::Pagination`
 * preset to show only the range.
 *
 * @renders wu-page-header
 * @arg title {string} - Page title, passed to `Woven::PageHeader`
 * @arg subtitle {string} - Page subtitle, passed to `Woven::PageHeader`
 * @arg isEmpty {boolean} [false] - Renders the `empty` block in place of the `body` block
 * @arg hideSwitcher {boolean} [false] - Hides the `switcher` row even when the block is given
 * @block action - Primary page actions in the header
 * @block summary - Content between the header and the switcher, such as stat cards
 * @block switcher - Row for tabs or a view switcher, spread between start and end
 * @block toolbar - Filters and search at the start of the toolbar row
 * @block toolbarEnd - Controls at the end of the toolbar row, before the table Options trigger
 * @block body - The list, usually a `Woven::DataTable`; yields a hash with `optionsTarget`, the element for `@optionsTarget`
 * @block empty - Shown in place of the body while `@isEmpty` is set
 * @block footer - Below the body; yields a hash with `Pager`, `Woven::Pagination` with `rangeOnly` set
 * @attribute ...attributes - Lands on the page root
 * @example hbs
 *   <Woven::ListPage @title="Vendors">
 *     <:body as |page|>
 *       <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @optionsTarget={{page.optionsTarget}} />
 *     </:body>
 *   </Woven::ListPage>
 * @example hbs
 *   <Woven::ListPage @title="Leases" @subtitle="Every lease in the active region." @isEmpty={{not this.rows.length}}>
 *     <:action>
 *       <Woven::Button @variant="brand" @icon="plus" @text="New Lease" />
 *     </:action>
 *     <:toolbar>
 *       <Woven::Input type="search" aria-label="Search leases" @value={{this.search}} @onInput={{this.setSearch}} />
 *     </:toolbar>
 *     <:body as |page|>
 *       <Woven::DataTable @columns={{this.columns}} @rows={{this.rows}} @showOptions={{true}} @optionsTarget={{page.optionsTarget}} />
 *     </:body>
 *     <:empty>
 *       <Woven::EmptyState @description="No leases match these filters." />
 *     </:empty>
 *     <:footer as |page|>
 *       <page.Pager @page={{1}} @limit={{50}} @total={{this.count}} />
 *     </:footer>
 *   </Woven::ListPage>
 * @since 1.0.0
 */
export default class WovenListPageComponent extends Component {
  <template>
    <div class="flex col gap-4" data-test-wu-list-page ...attributes>
      {{#if (has-block "action")}}
        <PageHeader @title={{@title}} @subtitle={{@subtitle}}>
          <:actions>{{yield to="action"}}</:actions>
        </PageHeader>
      {{else}}
        <PageHeader @title={{@title}} @subtitle={{@subtitle}} />
      {{/if}}

      {{#if (has-block "summary")}}
        <div data-test-wu-list-page-summary>{{yield to="summary"}}</div>
      {{/if}}

      {{#if (and (has-block "switcher") (not @hideSwitcher))}}
        <div
          class="flex between x-center gap-3 wrap"
          data-test-wu-list-page-switcher
        >
          {{yield to="switcher"}}
        </div>
      {{/if}}

      <div
        class="wu-list-page-toolbar flex x-center gap-3 wrap"
        data-test-wu-list-page-toolbar
      >
        {{yield to="toolbar"}}
        <div
          class="wu-list-page-toolbar-end flex x-center gap-3 wrap ms-auto"
          data-test-wu-list-page-toolbar-end
        >
          {{yield to="toolbarEnd"}}
          <div data-test-wu-list-page-options {{this.registerOptionsHost}}></div>
        </div>
      </div>

      {{#if @isEmpty}}
        {{yield to="empty"}}
      {{else}}
        {{yield (hash optionsTarget=this.optionsHost) to="body"}}
      {{/if}}

      {{#if (has-block "footer")}}
        {{yield
          (hash Pager=(component Pagination rangeOnly=true))
          to="footer"
        }}
      {{/if}}
    </div>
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
