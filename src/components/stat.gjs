import Component from '@glimmer/component';
import { SIZE_MAP } from './-constants.js';
import { LinkTo } from '@ember/routing';
import StatInner from './stat-inner.gjs';

// Only the change line takes a role in the kit; row and contentBleed have no kit equivalent.
const DELTA_ROLES = ['success', 'danger'];

/**
 * @component Woven::Stat
 * Shows one headline figure with its label and an optional change line.
 *
 * Renders a `LinkTo` with `@route`, an anchor with `@href`, else a `div`. All three share the inner
 * part `stat-inner`, which renders, in order: the optional icon in an `aria-hidden` span, the kit
 * `wu-stat-label`, the always present `wu-stat-value`, the `wu-stat-delta` change line and the
 * content block in a plain `div`. The kit stat has no icon or content part, so those two carry no
 * kit class. Only the change line takes a role.
 *
 * @renders wu-stat, wu-stat-label, wu-stat-value, wu-stat-delta
 * @arg label {string} - Kit `wu-stat-label`, muted, above the value
 * @arg value {string | number} - Kit `wu-stat-value`, the headline figure; always rendered
 * @arg delta {string} - Kit `wu-stat-delta` change line under the value
 * @arg variant {success | danger} - Role modifier on the change line only; other values render the muted change line
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg` value size; xs renders sm and xl renders lg; omitted renders the kit default
 * @arg icon {string} - Glyph text in an `aria-hidden` span with no kit styling, when no icon block is given
 * @arg route {string} - Renders the stat as a `LinkTo` to this route
 * @arg model {any} - With `@route`: one model, used when `@models` is not given
 * @arg models {array} - With `@route`: the models passed to `LinkTo`
 * @arg query {object} [{}] - With `@route`: query params passed to `LinkTo`
 * @arg href {string} - Renders the stat as an anchor; ignored when `@route` is set
 * @block icon - Custom icon content in an `aria-hidden` span; replaces `@icon`
 * @block content - Trails the value and change line in a plain `div`, for a sparkline or a note
 * @attribute ...attributes - Lands on the `wu-stat` root: the `LinkTo`, the anchor or the `div`
 * @example hbs
 *   <Woven::Stat @variant="success" @label="Occupancy rate" @value="94%" @delta="+2.1% this month" />
 * @example hbs
 *   <Woven::Stat @size="lg" @label="Large" @value="37" />
 * @example hbs
 *   <Woven::Stat @route="leases.index" @label="Open leases" @value="37" />
 * @since 1.0.0
 */
export default class WovenStatComponent extends Component {
  <template>
    {{! @route renders LinkTo, @href an anchor, else a div; all share stat-inner. }}
    {{#if @route}}
      <LinkTo
        @route={{@route}}
        @models={{this.linkModels}}
        @query={{this.linkQuery}}
        class={{this.classes}}
        data-test-wu-stat
        ...attributes
      >
        <StatInner
          @icon={{@icon}}
          @label={{@label}}
          @value={{@value}}
          @delta={{@delta}}
          @deltaClass={{this.deltaClasses}}
          @hasIconBlock={{has-block "icon"}}
          @hasContentBlock={{has-block "content"}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:content>{{yield to="content"}}</:content>
        </StatInner>
      </LinkTo>
    {{else if @href}}
      <a href={{@href}} class={{this.classes}} data-test-wu-stat ...attributes>
        <StatInner
          @icon={{@icon}}
          @label={{@label}}
          @value={{@value}}
          @delta={{@delta}}
          @deltaClass={{this.deltaClasses}}
          @hasIconBlock={{has-block "icon"}}
          @hasContentBlock={{has-block "content"}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:content>{{yield to="content"}}</:content>
        </StatInner>
      </a>
    {{else}}
      <div class={{this.classes}} data-test-wu-stat ...attributes>
        <StatInner
          @icon={{@icon}}
          @label={{@label}}
          @value={{@value}}
          @delta={{@delta}}
          @deltaClass={{this.deltaClasses}}
          @hasIconBlock={{has-block "icon"}}
          @hasContentBlock={{has-block "content"}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:content>{{yield to="content"}}</:content>
        </StatInner>
      </div>
    {{/if}}
  </template>

  get classes() {
    const size = SIZE_MAP[this.args.size];
    return size ? `wu-stat ${size}` : 'wu-stat';
  }

  get deltaClasses() {
    return DELTA_ROLES.includes(this.args.variant)
      ? `wu-stat-delta ${this.args.variant}`
      : 'wu-stat-delta';
  }

  get linkModels() {
    if (this.args.models) return this.args.models;
    return this.args.model === undefined ? [] : [this.args.model];
  }

  get linkQuery() {
    return this.args.query ?? {};
  }
}
