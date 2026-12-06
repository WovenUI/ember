import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Breadcrumb from '@wovenui/ember/components/breadcrumb';

export default class ClickExample extends Component {
  @tracked lastCrumb = 'none yet';

  get items() {
    return [
      { label: 'Properties', onClick: () => this.note('Properties') },
      { label: 'Riverside Tower', onClick: () => this.note('Riverside Tower') },
      { label: 'Unit 1204' },
    ];
  }

  @action
  note(label) {
    this.lastCrumb = label;
  }

  <template>
    <Breadcrumb @items={{this.items}} />
    <span class="wu-text sm muted" data-test-woven-crumb-clicked>Last clicked: {{this.lastCrumb}}</span>
  </template>
}
