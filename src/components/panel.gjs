import Component from '@glimmer/component';

// compact, raised and interactive have no CSS kit equivalent and render nothing.
/**
 * @component Woven::Panel
 * Groups related content on a padded surface with an optional header and footer.
 *
 * The header renders only for `@title` or a `header` block, the body only for a `body` or default
 * block, and the footer only for a `footer` block. Named blocks win over `@title` and the default block.
 *
 * @renders wu-panel, wu-panel-header, wu-panel-title, wu-panel-body, wu-panel-footer
 * @arg title {string} - Title in `wu-panel-title`, an `h3`, inside `wu-panel-header`
 * @block header - Content of `wu-panel-header`; replaces the title header
 * @block body - Content of `wu-panel-body`; wins over the default block
 * @block default - Body content when no `body` block is given
 * @block footer - Content of `wu-panel-footer`
 * @attribute ...attributes - Lands on the `wu-panel` element
 * @example hbs
 *   <Woven::Panel @title="Property Filters">
 *     <p class="wu-text sm muted">Default padded panel with a title.</p>
 *   </Woven::Panel>
 * @example hbs
 *   <Woven::Panel @title="Unit Maintenance">
 *     <:body>Next inspection in three days.</:body>
 *     <:footer><Woven::Button @variant="brand" @size="sm" @text="Save" /></:footer>
 *   </Woven::Panel>
 * @since 1.0.0
 */
export default class WovenPanelComponent extends Component {
  <template>
    {{! Named blocks take priority; a plain default block renders into the body slot. }}
    <div class="wu-panel" data-test-wu-panel ...attributes>
      {{#if (has-block "header")}}
        <div class="wu-panel-header" data-test-wu-panel-header>
          {{yield to="header"}}
        </div>
      {{else if this.showHeader}}
        <div class="wu-panel-header" data-test-wu-panel-header>
          <h3 class="wu-panel-title" data-test-wu-panel-title>{{@title}}</h3>
        </div>
      {{/if}}

      {{#if (has-block "body")}}
        <div class="wu-panel-body" data-test-wu-panel-body>
          {{yield to="body"}}
        </div>
      {{else if (has-block)}}
        <div class="wu-panel-body" data-test-wu-panel-body>
          {{yield}}
        </div>
      {{/if}}

      {{#if (has-block "footer")}}
        <div class="wu-panel-footer" data-test-wu-panel-footer>
          {{yield to="footer"}}
        </div>
      {{/if}}
    </div>
  </template>

  get showHeader() {
    return Boolean(this.args.title);
  }
}
