import Component from '@glimmer/component';
import PageHeader from './page-header.gjs';
import Breadcrumb from './breadcrumb.gjs';

/**
 * @component Woven::DetailPage
 * Lays out a record page: a page header with parent crumbs, title, meta and actions, then the body.
 *
 * Composes `Woven::PageHeader` with a compact, parents only `Woven::Breadcrumb`, never a back
 * button; the title is the page's `h1`. The column of header and body uses core utilities
 * (`flex col gap-6`).
 *
 * @renders wu-page-header, wu-breadcrumb
 * @arg crumbs {array} - Breadcrumb items for the parent pages, as `Woven::Breadcrumb` `@items`; every crumb is a link
 * @arg title {string} - Page title in the header `h1`
 * @arg titleFallback {string} - Title used when `@title` is empty, so a record without a name still gets an `h1`
 * @arg subtitle {string} - Line under the title
 * @block meta - Tags and status beside the title
 * @block actions - Record actions at the end of the header
 * @block body - Page content under the header, usually cards
 * @attribute ...attributes - Lands on the outer column element
 * @example hbs
 *   <Woven::DetailPage
 *     @crumbs={{array (hash label="Leases" route="leases.index")}}
 *     @title="Unit 101, Sample Tower"
 *     @subtitle="Lease L-1001"
 *   >
 *     <:meta>
 *       <Woven::Tag @variant="success" @text="Active" />
 *     </:meta>
 *     <:actions>
 *       <Woven::Button @variant="brand" @text="Renew" />
 *     </:actions>
 *     <:body>
 *       <Woven::Card @title="Summary">...</Woven::Card>
 *     </:body>
 *   </Woven::DetailPage>
 * @example hbs
 *   <Woven::DetailPage
 *     @crumbs={{array (hash label="Contacts" route="contacts.index")}}
 *     @title={{this.contact.name}}
 *     @titleFallback="Unnamed contact"
 *   >
 *     <:body>...</:body>
 *   </Woven::DetailPage>
 * @since 1.0.0
 */
export default class WovenDetailPageComponent extends Component {
  <template>
    <div class="flex col gap-6" data-test-wu-detail-page ...attributes>
      {{#if (has-block "meta")}}
        {{#if (has-block "actions")}}
          <PageHeader @title={{this.title}} @subtitle={{@subtitle}}>
            <:breadcrumb>
              <Breadcrumb
                @items={{@crumbs}}
                @compact={{true}}
                @parentsOnly={{true}}
              />
            </:breadcrumb>
            <:meta>{{yield to="meta"}}</:meta>
            <:actions>{{yield to="actions"}}</:actions>
          </PageHeader>
        {{else}}
          <PageHeader @title={{this.title}} @subtitle={{@subtitle}}>
            <:breadcrumb>
              <Breadcrumb
                @items={{@crumbs}}
                @compact={{true}}
                @parentsOnly={{true}}
              />
            </:breadcrumb>
            <:meta>{{yield to="meta"}}</:meta>
          </PageHeader>
        {{/if}}
      {{else if (has-block "actions")}}
        <PageHeader @title={{this.title}} @subtitle={{@subtitle}}>
          <:breadcrumb>
            <Breadcrumb
              @items={{@crumbs}}
              @compact={{true}}
              @parentsOnly={{true}}
            />
          </:breadcrumb>
          <:actions>{{yield to="actions"}}</:actions>
        </PageHeader>
      {{else}}
        <PageHeader @title={{this.title}} @subtitle={{@subtitle}}>
          <:breadcrumb>
            <Breadcrumb
              @items={{@crumbs}}
              @compact={{true}}
              @parentsOnly={{true}}
            />
          </:breadcrumb>
        </PageHeader>
      {{/if}}

      {{yield to="body"}}
    </div>
  </template>

  // No @title and no @titleFallback is the crumb-only header.
  get title() {
    return this.args.title || this.args.titleFallback;
  }
}
