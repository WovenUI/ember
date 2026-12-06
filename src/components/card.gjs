import Component from '@glimmer/component';

// compact, flat, raised, interactive, accent and selected have no CSS kit equivalent and render nothing.
/**
 * @component Woven::Card
 * Groups related content in a bordered surface with an optional header, body and footer.
 *
 * A header renders from a `header` block, else from `@title` and `@subtitle`. The body renders
 * from a `body` block, else from the default block; with neither there is no body. Put the kit
 * `wu-card-link` class on the one real link to stretch it over the whole card. For label and value
 * rows inside a card, use `Woven::InfoRow`.
 *
 * @renders wu-card, wu-card-header, wu-card-title, wu-card-body, wu-card-footer
 * @arg title {string} - Kit `wu-card-title` heading (`h3`) in a `wu-card-header`; a header renders when a title or subtitle is given
 * @arg subtitle {string} - Muted line under the title, core `text-sm text-muted`
 * @block header - Content of `wu-card-header`; replaces the title and subtitle header
 * @block body - Content of `wu-card-body`; wins over the default block
 * @block default - Body content when no `body` block is given
 * @block footer - Content of `wu-card-footer`, usually actions
 * @attribute ...attributes - Lands on the `wu-card` element
 * @example hbs
 *   <Woven::Card @title="Riverside Tower" @subtitle="Unit 204">
 *     <p class="wu-text sm muted">Sea-facing unit, fully furnished.</p>
 *   </Woven::Card>
 * @example hbs
 *   <Woven::Card @title="Occupancy" @subtitle="This month">
 *     <:body>
 *       <p class="wu-text sm muted">Named-block body content.</p>
 *     </:body>
 *     <:footer>
 *       <Woven::Button @size="sm" @text="View report" />
 *     </:footer>
 *   </Woven::Card>
 * @example hbs
 *   <Woven::Card>
 *     <h3 class="wu-card-title">
 *       <a class="wu-card-link" href="#card-slots">Riverside Tower</a>
 *     </h3>
 *   </Woven::Card>
 * @since 1.0.0
 */
export default class WovenCardComponent extends Component {
  <template>
    {{! Named blocks take priority; a plain default block renders into the body slot. }}
    <div class="wu-card" data-test-wu-card ...attributes>
      {{#if (has-block "header")}}
        <div class="wu-card-header" data-test-wu-card-header>
          {{yield to="header"}}
        </div>
      {{else if this.showHeader}}
        <div class="wu-card-header" data-test-wu-card-header>
          <div>
            {{#if @title}}
              <h3 class="wu-card-title" data-test-wu-card-title>{{@title}}</h3>
            {{/if}}
            {{#if @subtitle}}
              <p class="text-sm text-muted" data-test-wu-card-subtitle>{{@subtitle}}</p>
            {{/if}}
          </div>
        </div>
      {{/if}}

      {{#if (has-block "body")}}
        <div class="wu-card-body" data-test-wu-card-body>
          {{yield to="body"}}
        </div>
      {{else if (has-block)}}
        <div class="wu-card-body" data-test-wu-card-body>
          {{yield}}
        </div>
      {{/if}}

      {{#if (has-block "footer")}}
        <div class="wu-card-footer" data-test-wu-card-footer>
          {{yield to="footer"}}
        </div>
      {{/if}}
    </div>
  </template>

  get showHeader() {
    return Boolean(this.args.title || this.args.subtitle);
  }
}
