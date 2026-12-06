import Component from '@glimmer/component';
import { VARIANTS } from './-constants.js';

/**
 * @component Woven::Badge
 * Shows a short label, a count or a status dot, inline or pinned to the corner of its block content.
 *
 * With a default block the badge wraps the content in `wu-badge-host` and pins a solid corner
 * bubble to it. With `@count` it is a standalone solid count; with `@isDot` a dot; otherwise an
 * inline pill. A number above `@max` renders as `max+`, isolated left to right so it never reads
 * `+max` in right to left.
 *
 * @renders wu-badge, wu-badge-host, wu-dot
 * @arg variant {brand | success | warning | danger | info} - Kit role modifier of the same name; secondary and unknown values render the neutral badge
 * @arg value {string | number} - Displayed content; 0 still displays; with a block, null or undefined hides the corner bubble
 * @arg text {string} - Alias of `@value` for label badges; `@value` wins when both are given
 * @arg max {number} - Numeric cap; a larger numeric value renders as `max+`
 * @arg solid {boolean} [false] - Kit `solid` modifier on the inline pill
 * @arg isDot {boolean} [false] - Renders a `wu-dot` with no value; a corner dot is never hidden for lacking one
 * @arg count {boolean} [false] - Standalone solid count with no anchor element; danger when no `@variant` is passed
 * @arg hidden {boolean} [false] - With a block, hides the corner bubble and keeps the wrapped content; no effect without a block
 * @block default - Content to pin the badge to; the corner bubble is danger when no `@variant` is passed
 * @attribute ...attributes - Lands on `wu-badge-host` with a block, else on the badge or dot
 * @example hbs
 *   <Woven::Badge @variant="success" @text="Active" />
 * @example hbs
 *   <Woven::Badge @value={{this.unread}} @max={{99}}>
 *     <Woven::Button @shape="square" @icon="bell" aria-label="Notifications" />
 *   </Woven::Badge>
 * @example hbs
 *   <Woven::Badge @count={{true}} @value={{3}} />
 * @since 1.0.0
 */
export default class WovenBadgeComponent extends Component {
  <template>
    {{! Count bubbles and capped plain values isolate as LTR so "99+" never reads "+99" under RTL; text labels keep their own direction. }}
    {{#if (has-block)}}
      <span class="wu-badge-host" data-test-wu-badge-wrap ...attributes>
        {{yield}}

        {{#unless this.isHidden}}
          <span class={{this.cornerClasses}} data-test-wu-badge>
            {{#unless @isDot}}
              <bdi dir="ltr">{{this.displayValue}}</bdi>
            {{/unless}}
          </span>
        {{/unless}}
      </span>
    {{else if this.isCount}}
      {{! Standalone count bubble, no anchor element. }}
      <span class={{this.countClasses}} data-test-wu-badge ...attributes>
        {{#unless @isDot}}<bdi dir="ltr">{{this.displayValue}}</bdi>{{/unless}}
      </span>
    {{else if @isDot}}
      <span class={{this.dotClasses}} data-test-wu-badge ...attributes></span>
    {{else}}
      <span class={{this.classes}} data-test-wu-badge ...attributes>
        {{#if this.isOverflow}}
          <bdi dir="ltr">{{this.displayValue}}</bdi>
        {{else}}
          {{this.displayValue}}
        {{/if}}
      </span>
    {{/if}}
  </template>

  get role() {
    return VARIANTS.includes(this.args.variant) ? this.args.variant : null;
  }

  get countRole() {
    return this.args.variant === undefined ? 'danger' : this.role;
  }

  get classes() {
    const parts = ['wu-badge'];

    if (this.role) {
      parts.push(this.role);
    }
    if (this.args.solid) {
      parts.push('solid');
    }

    return parts.join(' ');
  }

  get dotClasses() {
    return this.role ? `wu-dot ${this.role}` : 'wu-dot';
  }

  // Count bubble has no block content to anchor a pill badge to.
  get isCount() {
    return Boolean(this.args.count);
  }

  get countClasses() {
    const parts = this.args.isDot ? ['wu-dot'] : ['wu-badge', 'solid'];

    if (this.countRole) {
      parts.push(this.countRole);
    }

    return parts.join(' ');
  }

  get cornerClasses() {
    return `${this.countClasses} corner`;
  }

  // @text aliases @value, whichever reads naturally for count vs label.
  get resolvedValue() {
    return this.args.value !== undefined && this.args.value !== null
      ? this.args.value
      : this.args.text;
  }

  get hasValue() {
    const value = this.resolvedValue;
    return value !== undefined && value !== null;
  }

  // A dot badge carries no value, so it must not be hidden for lacking one.
  get isHidden() {
    return Boolean(this.args.hidden) || (!this.hasValue && !this.args.isDot);
  }

  // Only a number above @max is capped to "N+"; text labels pass through untouched.
  get isOverflow() {
    const numericValue = Number(this.resolvedValue);
    const numericMax = Number(this.args.max);
    return Number.isFinite(numericValue) && Number.isFinite(numericMax) && numericValue > numericMax;
  }

  get displayValue() {
    return this.isOverflow ? `${Number(this.args.max)}+` : this.resolvedValue;
  }
}
