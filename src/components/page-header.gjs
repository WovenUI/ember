import Component from '@glimmer/component';
import { or } from 'ember-truth-helpers';

/**
 * @component Woven::PageHeader
 * Heads a page with its title, a subtitle, a breadcrumb row, meta facts and actions.
 *
 * The title renders as the page `h1`. A `breadcrumb` block renders as a direct child, so the kit
 * gives it its own row above the title. The main column renders only when there is a title,
 * a subtitle or a `meta` block.
 *
 * @renders wu-page-header, wu-page-header-main, wu-page-header-title, wu-page-header-text, wu-page-header-actions
 * @arg title {string} - Page title in `wu-page-header-title`, an `h1`
 * @arg subtitle {string} - Line under the title in `wu-page-header-text`
 * @arg bordered {boolean} [false] - Kit `divided` modifier: a rule and padding under the header
 * @block breadcrumb - Trail on its own row above the title; pass a `Woven::Breadcrumb`
 * @block meta - Tags, badges and short facts beside the title, in a muted small text row
 * @block actions - Buttons in `wu-page-header-actions`, aligned to the inline end
 * @attribute ...attributes - Lands on the `header` element
 * @example hbs
 *   <Woven::PageHeader @title="Riverside Tower" @subtitle="42 units, South Congress" @bordered={{true}} />
 * @example hbs
 *   <Woven::PageHeader @title="Riverside Tower">
 *     <:breadcrumb><Woven::Breadcrumb @items={{this.crumbs}} /></:breadcrumb>
 *     <:meta><Woven::Tag @variant="success" @text="Active" /></:meta>
 *   </Woven::PageHeader>
 * @example hbs
 *   <Woven::PageHeader @title="Riverside Tower">
 *     <:actions>
 *       <Woven::Button @size="sm" @text="Export" />
 *       <Woven::Button @variant="brand" @size="sm" @text="Add Unit" />
 *     </:actions>
 *   </Woven::PageHeader>
 * @since 1.0.0
 */
export default class WovenPageHeaderComponent extends Component {
  <template>
    {{! A breadcrumb block renders as a direct child, so the kit gives it its own row above the title. }}
    <header class={{this.classes}} data-test-wu-page-header ...attributes>
      {{#if (has-block "breadcrumb")}}
        {{yield to="breadcrumb"}}
      {{/if}}

      {{#if (or @title @subtitle (has-block "meta"))}}
        <div class="wu-page-header-main">
          {{#if (has-block "meta")}}
            <div class="flex x-center gap-3 wrap">
              {{#if @title}}
                <h1 class="wu-page-header-title" data-test-wu-page-header-title>
                  {{@title}}
                </h1>
              {{/if}}
              <div class="flex x-center gap-2 wrap text-sm text-muted" data-test-wu-page-header-meta>
                {{yield to="meta"}}
              </div>
            </div>
          {{else if @title}}
            <h1 class="wu-page-header-title" data-test-wu-page-header-title>
              {{@title}}
            </h1>
          {{/if}}

          {{#if @subtitle}}
            <p class="wu-page-header-text" data-test-wu-page-header-subtitle>{{@subtitle}}</p>
          {{/if}}
        </div>
      {{/if}}

      {{#if (has-block "actions")}}
        <div class="wu-page-header-actions" data-test-wu-page-header-actions>
          {{yield to="actions"}}
        </div>
      {{/if}}
    </header>
  </template>

  get classes() {
    return this.args.bordered ? 'wu-page-header divided' : 'wu-page-header';
  }
}
