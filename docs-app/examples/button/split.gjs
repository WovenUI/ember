import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import SplitButton from '@wovenui/ember/components/split-button';

export default class SplitExample extends Component {
  @tracked last = 'Nothing chosen yet.';

  choices = [
    { value: 'csv', label: 'Export CSV' },
    { value: 'xlsx', label: 'Export XLSX' },
    { value: 'template', label: 'Download sample file' },
  ];

  @action
  runImport() {
    this.last = 'Primary action: Import.';
  }

  @action
  pick(value, close) {
    this.last = `Menu action: ${value}.`;
    close();
  }

  <template>
    <SplitButton
      @label="Import"
      @icon="upload-simple"
      @menuLabel="Import and export"
      @onClick={{this.runImport}}
    >
      <:menu as |close|>
        <div role="group" aria-label="Import and export">
          {{#each this.choices as |choice|}}
            <button
              type="button"
              class="wu-dropdown-item"
              role="menuitem"
              tabindex="-1"
              {{on "click" (fn this.pick choice.value close)}}
            >{{choice.label}}</button>
          {{/each}}
        </div>
      </:menu>
    </SplitButton>
    <p class="woven-note">{{this.last}}</p>
  </template>
}
