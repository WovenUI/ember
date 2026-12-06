import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import Tag from '@wovenui/ember/components/tag';

export default class ClosableExample extends Component {
  @tracked lastClosed = 'none yet';

  @action
  noteClose(label) {
    this.lastClosed = label;
  }

  <template>
    <Tag
      @variant="info"
      @closable={{true}}
      @text="Closable"
      @onClose={{fn this.noteClose "Closable"}}
    />
    <span class="wu-text sm muted">Last closed: {{this.lastClosed}}</span>
  </template>
}
