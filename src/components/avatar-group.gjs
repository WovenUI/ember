import Component from '@glimmer/component';

/**
 * @component Woven::AvatarGroup
 * Overlaps several avatars into one stack, for assignees and participants.
 *
 * Takes no arguments. Pass `role="group"` and an `aria-label` when the stack names a set of
 * people; an overflow count is an ordinary `Woven::Avatar` with initials such as `+3`.
 *
 * @renders wu-avatar-group
 * @block default - The `Woven::Avatar` items
 * @attribute ...attributes - Lands on the `wu-avatar-group` element
 * @example hbs
 *   <Woven::AvatarGroup>
 *     <Woven::Avatar @initials="AM" />
 *     <Woven::Avatar @initials="SQ" />
 *   </Woven::AvatarGroup>
 * @example hbs
 *   <Woven::AvatarGroup role="group" aria-label="Assignees">
 *     <Woven::Avatar @initials="AM" @size="sm" />
 *     <Woven::Avatar @initials="+3" @size="sm" />
 *   </Woven::AvatarGroup>
 * @since 1.0.0
 */
export default class WovenAvatarGroupComponent extends Component {
  <template>
    <div class={{this.classes}} data-test-wu-avatar-group ...attributes>
      {{yield}}
    </div>
  </template>

  get classes() {
    return 'wu-avatar-group';
  }
}
