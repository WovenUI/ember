import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { runTask } from 'ember-lifeline';
import Icon from '@wovenui/ember/components/icon';

const COPIED_RESET = 1500;

export default class CopyExample extends Component {
  @tracked copied = false;

  apiKey = 'woven_live_7f3a9c2e';

  get copyClasses() {
    return this.copied ? 'wu-clipboard-copy is-copied' : 'wu-clipboard-copy';
  }

  @action
  async copyKey() {
    if (!navigator.clipboard) {
      return;
    }
    await navigator.clipboard.writeText(this.apiKey);
    this.copied = true;
    runTask(this, () => (this.copied = false), COPIED_RESET);
  }

  <template>
    <div class={{this.copyClasses}}>
      <input class="wu-clipboard-copy__input" value={{this.apiKey}} readonly aria-label="API key" />
      {{#if this.copied}}
        <span class="wu-clipboard-copy__feedback" role="status">Copied</span>
      {{/if}}
      <button type="button" class="wu-clipboard-copy__button" aria-label="Copy API key" {{on "click" this.copyKey}}>
        <Icon @icon="copy" />
      </button>
    </div>
  </template>
}
