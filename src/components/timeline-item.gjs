import Component from '@glimmer/component';
import { VARIANTS } from './-constants.js';
import { or } from 'ember-truth-helpers';

// active sets aria-current="step"; complete has no kit equivalent, earlier items fill on their own.
/**
 * @component Woven::TimelineItem
 * One event on a `Woven::Timeline`: title, time, body and a trailing meta line.
 *
 * Renders the kit `wu-timeline-item` as an `li`. The title paragraph renders when `@title` or an
 * icon block is given; the default block replaces `@description`. There is no completed state:
 * earlier items fill on their own once one item is `@active`.
 *
 * @renders wu-timeline-item, wu-timeline-title, wu-timeline-time, wu-timeline-text
 * @arg title {string} - Kit `wu-timeline-title` paragraph
 * @arg timestamp {string} - Kit `wu-timeline-time` line under the title
 * @arg description {string} - Kit `wu-timeline-text` paragraph when no block is given
 * @arg meta {string} - A second `wu-timeline-time` line after the body, for example the actor
 * @arg variant {brand | success | warning | danger | info} - Kit role modifier on the item: marker color, plus a shape for success, warning and danger; other values render the default marker
 * @arg active {boolean} [false] - Marks the current step of a progress rail
 * @block default - Body content; replaces `@description`
 * @block icon - Glyph inside the title paragraph, in an `aria-hidden` span
 * @attribute ...attributes - Lands on the `wu-timeline-item` element
 * @state aria-current - "step" while `@active` is set
 * @example hbs
 *   <Woven::TimelineItem @title="Bounced" @variant="danger" @timestamp="12:00" @description="Check returned by the bank." />
 * @example hbs
 *   <Woven::TimelineItem @title="Payment received" @timestamp="Today">
 *     <:icon><Woven::Icon @icon="check" /></:icon>
 *     <:default><Woven::Tag @variant="success" @text="$8,500" /></:default>
 *   </Woven::TimelineItem>
 * @since 1.0.0
 */
export default class WovenTimelineItemComponent extends Component {
  <template>
    <li
      class={{this.classes}}
      aria-current={{if @active "step"}}
      data-test-wu-timeline-item
      ...attributes
    >
      {{#if (or @title (has-block "icon"))}}
        <p class="wu-timeline-title" data-test-wu-timeline-title>
          {{#if (has-block "icon")}}
            <span aria-hidden="true">{{yield to="icon"}}</span>
          {{/if}}
          {{@title}}
        </p>
      {{/if}}

      {{#if @timestamp}}
        <span class="wu-timeline-time" data-test-wu-timeline-timestamp>{{@timestamp}}</span>
      {{/if}}

      {{#if (has-block)}}
        {{yield}}
      {{else if @description}}
        <p class="wu-timeline-text" data-test-wu-timeline-description>{{@description}}</p>
      {{/if}}

      {{#if @meta}}
        <span class="wu-timeline-time" data-test-wu-timeline-meta>{{@meta}}</span>
      {{/if}}
    </li>
  </template>

  get classes() {
    return VARIANTS.includes(this.args.variant)
      ? `wu-timeline-item ${this.args.variant}`
      : 'wu-timeline-item';
  }
}
