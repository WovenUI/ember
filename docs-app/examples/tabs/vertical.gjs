import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Tabs from '@wovenui/ember/components/tabs';
import Text from '@wovenui/ember/components/text';

export default class VerticalExample extends Component {
  @tracked activeTab = 'overview';

  tabs = [
    { id: 'overview', label: 'Overview', icon: 'squares-four' },
    { id: 'lease', label: 'Lease', icon: 'file-text', count: 1 },
    { id: 'checks', label: 'Checks', icon: 'bank', count: 4 },
    { id: 'maintenance', label: 'Maintenance', icon: 'wrench', disabled: true },
  ];

  @action
  select(tabId) {
    this.activeTab = tabId;
  }

  <template>
    <Tabs @tabs={{this.tabs}} @vertical={{true}} @activeTab={{this.activeTab}} @onChange={{this.select}} as |tabId|>
      <Text @text="Panel for {{tabId}}." />
    </Tabs>
  </template>
}
