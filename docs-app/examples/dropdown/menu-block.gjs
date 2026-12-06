import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq, fn } from '@ember/helper';
import { on } from '@ember/modifier';
import { LinkTo } from '@ember/routing';
import Button from '@wovenui/ember/components/button';
import Dropdown from '@wovenui/ember/components/dropdown';

const sortChoices = [
  { value: 'newest', label: 'Newest first' },
  { value: 'oldest', label: 'Oldest first' },
  { value: 'rent', label: 'Highest rent' },
];

export default class MenuBlockExample extends Component {
  @tracked sortOrder = 'newest';
  @tracked openCount = 0;

  @action
  noteOpen() {
    this.openCount += 1;
  }

  @action
  pickSort(value) {
    this.sortOrder = value;
  }

  <template>
    <Dropdown @onOpen={{this.noteOpen}}>
      <:trigger as |toggle isOpen|>
        <Button
          @text="Sort"
          @onClick={{toggle}}
          class="caret"
          aria-haspopup="menu"
          aria-expanded={{if isOpen "true" "false"}}
        />
      </:trigger>
      <:menu as |close|>
        <div role="group" aria-label="Sort">
          {{#each sortChoices as |choice|}}
            <button
              type="button"
              class="wu-dropdown-item"
              role="menuitemradio"
              aria-checked={{if (eq this.sortOrder choice.value) "true" "false"}}
              tabindex="-1"
              {{on "click" (fn this.pickSort choice.value)}}
            >{{choice.label}}</button>
          {{/each}}
          <hr class="wu-dropdown-separator" />
          <LinkTo @route="woven.index" class="wu-dropdown-item" role="menuitem" tabindex="-1">Overview page</LinkTo>
          <button
            type="button"
            class="wu-dropdown-item"
            role="menuitem"
            tabindex="-1"
            {{on "click" close}}
          >Close</button>
        </div>
      </:menu>
    </Dropdown>
    <span class="wu-text sm muted">Sort: {{this.sortOrder}}, opened {{this.openCount}} times</span>
  </template>
}
