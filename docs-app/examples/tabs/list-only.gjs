import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Tabs from '@wovenui/ember/components/tabs';

export default class ListOnlyExample extends Component {
  @tracked activeTab = 'overview';

  tabs = [
    { id: 'overview', label: 'Overview' },
    { id: 'lease', label: 'Lease' },
    { id: 'checks', label: 'Checks' },
  ];

  @action
  select(tabId) {
    this.activeTab = tabId;
  }

  <template>
    <Tabs @tabs={{this.tabs}} @activeTab={{this.activeTab}} @onChange={{this.select}} />
  </template>
}
