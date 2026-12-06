import Component from '@glimmer/component';
import { SIZE_MAP } from './-constants.js';

const PRESENCE = Object.freeze({
  brand: 'offline',
  secondary: 'offline',
  success: 'online',
  warning: 'away',
  danger: 'busy',
  info: 'offline',
});

/**
 * @component Woven::Avatar
 * Shows a person or entity as an image, initials or a glyph, with an optional presence dot.
 *
 * The first available of `@src`, `@initials` and `@icon` renders. The accessible name is the
 * name plus the presence word (`Nina, online`): on the image as `alt`, otherwise as `aria-label`
 * with `role="img"`. The name is `@alt`, falling back to `@initials` when there is no image.
 *
 * @renders wu-avatar
 * @arg src {string} - Image URL; when set, initials and icon are ignored
 * @arg alt {string} - Name of the person; image `alt`, or the `aria-label` when there is no image
 * @arg initials {string} - Text fallback when there is no image; also the accessible name when `@alt` is not passed
 * @arg icon {string} - Literal glyph fallback when there is neither image nor initials; hidden from assistive technology
 * @arg size {xs | sm | md | lg | xl} [md] - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`, md adds no modifier
 * @arg square {boolean} [false] - Kit `tile` modifier: rounded square instead of a circle
 * @arg status {success | warning | danger | secondary | brand | info} - Presence dot: success online, warning away, danger busy; secondary, brand and info offline; unknown values render no dot
 * @attribute ...attributes - Lands on the `wu-avatar` element
 * @state data-status - Kit presence word on the root: `online`, `away`, `busy` or `offline`
 * @state role - `img` on the root when there is no image and an accessible name exists
 * @example hbs
 *   <Woven::Avatar @src="https://i.pravatar.cc/100?img=12" @alt="Nina Petrova" />
 * @example hbs
 *   <Woven::Avatar @initials="AM" @status="success" />
 * @example hbs
 *   <Woven::Avatar @initials="SQ" @size="lg" @square={{true}} />
 * @since 1.0.0
 */
export default class WovenAvatarComponent extends Component {
  <template>
    <span
      class={{this.classes}}
      role={{this.role}}
      aria-label={{this.ariaLabel}}
      data-status={{this.dataStatus}}
      data-test-wu-avatar
      ...attributes
    >
      {{#if this.hasImage}}
        <img src={{@src}} alt={{this.imageAlt}} data-test-wu-avatar-image />
      {{else if this.hasInitials}}
        <span data-test-wu-avatar-initials>{{@initials}}</span>
      {{else if this.hasIcon}}
        <span aria-hidden="true" data-test-wu-avatar-icon>{{@icon}}</span>
      {{/if}}
    </span>
  </template>

  get classes() {
    const parts = ['wu-avatar'];
    const size = SIZE_MAP[this.args.size];

    if (size) {
      parts.push(size);
    }
    if (this.args.square) {
      parts.push('tile');
    }

    return parts.join(' ');
  }

  get dataStatus() {
    return PRESENCE[this.args.status];
  }

  // Kit contract: the name plus the presence word, as aria-label or image alt.
  get label() {
    const name = this.hasImage
      ? this.args.alt
      : (this.args.alt ?? this.args.initials);
    const parts = [name, this.dataStatus].filter(Boolean);
    return parts.length ? parts.join(', ') : undefined;
  }

  get role() {
    return !this.hasImage && this.label ? 'img' : undefined;
  }

  get ariaLabel() {
    return this.hasImage ? undefined : this.label;
  }

  get imageAlt() {
    return this.label ?? '';
  }

  get hasImage() {
    return Boolean(this.args.src);
  }

  get hasInitials() {
    return !this.hasImage && Boolean(this.args.initials);
  }

  get hasIcon() {
    return !this.hasImage && !this.hasInitials && Boolean(this.args.icon);
  }
}
