import Component from '@glimmer/component';
import Avatar from '../avatar.gjs';
import Empty from './empty.gjs';

export default class WovenCellPersonComponent extends Component {
  <template>
    {{#if this.name}}
      <span
        class="flex x-center gap-2 whitespace-nowrap text-regular"
        data-test-wu-cell-person
      >
        <Avatar @size="xs" @initials={{this.initials}} />
        <span
          class="overflow-label"
          title={{this.name}}
          data-test-wu-cell-person-name
        >{{this.name}}</span>
      </span>
    {{else}}
      <Empty />
    {{/if}}
  </template>

  get name() {
    const name = this.args.name ?? this.args.value;
    return name === null || name === undefined ? '' : String(name).trim();
  }

  // First letters of the first two words when @initials is not passed.
  get initials() {
    if (this.args.initials) return this.args.initials;
    return this.name
      .split(/\s+/)
      .slice(0, 2)
      .map((word) => word.charAt(0).toUpperCase())
      .join('');
  }
}
