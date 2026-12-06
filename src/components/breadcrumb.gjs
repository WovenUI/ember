import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { LinkTo } from '@ember/routing';

/**
 * @component Woven::Breadcrumb
 * Shows the path to the current page as a trail of links.
 *
 * Renders a `nav` labeled "Breadcrumb" around an ordered list. Each item is an object with
 * `label` and one of `route` (a `LinkTo`, with `model` or `models`), `onClick` (a button) or
 * `href` (an anchor, `#` when none is given), checked in that order. The last item is the
 * current page and renders as plain text unless `@parentsOnly` is set.
 *
 * @renders wu-breadcrumb, wu-breadcrumb-list, wu-breadcrumb-item, wu-breadcrumb-link
 * @arg items {array} [[]] - Objects with `label` and one of `route`, `onClick` or `href`; `models` wins over `model` for a route
 * @arg parentsOnly {boolean} [false] - Every item is a parent link and none is marked current; use in a page header whose title names the current page
 * @arg compact {boolean} [false] - Kit `sm` modifier: smaller type
 * @arg separator {slash} - Kit `slash` modifier: a slash instead of the chevron; other values keep the chevron
 * @attribute ...attributes - Lands on the `wu-breadcrumb` nav element
 * @state aria-current - `page` on the text of the last item, unless `@parentsOnly` is set
 * @example hbs
 *   <Woven::Breadcrumb @items={{this.breadcrumbItems}} />
 * @example hbs
 *   <Woven::Breadcrumb @items={{this.routeItems}} @compact={{true}} @parentsOnly={{true}} />
 * @example hbs
 *   <Woven::Breadcrumb @items={{this.breadcrumbItems}} @separator="slash" />
 * @since 1.0.0
 */
export default class WovenBreadcrumbComponent extends Component {
  <template>
    {{! Block param is `crumb`, avoids shadowing HTML elements. }}
    <nav class={{this.classes}} aria-label="Breadcrumb" data-test-wu-breadcrumb ...attributes>
      <ol class="wu-breadcrumb-list">
        {{#each this.items key="@index" as |crumb|}}
          <li class="wu-breadcrumb-item" data-test-wu-breadcrumb-item>
            {{#if crumb.current}}
              <span aria-current="page" data-test-wu-breadcrumb-current>
                {{crumb.label}}
              </span>
            {{else if crumb.route}}
              <LinkTo
                @route={{crumb.route}}
                @models={{crumb.linkModels}}
                class="wu-breadcrumb-link"
                data-test-wu-breadcrumb-link
              >
                {{crumb.label}}
              </LinkTo>
            {{else if crumb.onClick}}
              <button
                type="button"
                class="wu-breadcrumb-link"
                data-test-wu-breadcrumb-link
                {{on "click" crumb.onClick}}
              >
                {{crumb.label}}
              </button>
            {{else}}
              <a href={{if crumb.href crumb.href "#"}} class="wu-breadcrumb-link" data-test-wu-breadcrumb-link>
                {{crumb.label}}
              </a>
            {{/if}}
          </li>
        {{/each}}
      </ol>
    </nav>
  </template>

  get classes() {
    const parts = ['wu-breadcrumb'];
    if (this.args.separator === 'slash') {
      parts.push('slash');
    }
    if (this.args.compact) {
      parts.push('sm');
    }
    return parts.join(' ');
  }

  // @parentsOnly: every item is a link to an ancestor; the current page is the host's h1.
  get items() {
    const items = this.args.items || [];
    const lastIndex = this.args.parentsOnly ? -1 : items.length - 1;
    return items.map((item, index) => ({
      ...item,
      current: index === lastIndex,
      linkModels: item.models ?? (item.model == null ? [] : [item.model]),
    }));
  }
}
