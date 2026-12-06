import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';

export default class ChipsExample extends Component {
  chips = ['Parking', 'Pool', 'Gym', 'Balcony', 'Furnished'];
  @tracked selected = ['Pool'];

  isSelected = (chip) => this.selected.includes(chip);

  @action
  toggle(chip) {
    this.selected = this.selected.includes(chip)
      ? this.selected.filter((c) => c !== chip)
      : [...this.selected, chip];
  }

  <template>
    {{#each this.chips as |chip|}}
      <button
        type="button"
        class="wu-tag"
        aria-pressed={{if (this.isSelected chip) "true" "false"}}
        {{on "click" (fn this.toggle chip)}}
      >{{chip}}</button>
    {{/each}}
  </template>
}
