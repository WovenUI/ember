import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq } from '@ember/helper';
import Tabs from '@wovenui/ember/components/tabs';
import Text from '@wovenui/ember/components/text';

export default class ControlledExample extends Component {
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
    <Tabs
      @tabs={{this.tabs}}
      @activeTab={{this.activeTab}}
      @onChange={{this.select}}
      as |tabId|
    >
      {{#if (eq tabId "overview")}}
        <Text @text="Unit 1204, Riverside Tower, 2BR, river view, currently leased." />
      {{else if (eq tabId "lease")}}
        <Text @text="Leased to Carlos Rivera, $8,500/month, renews Dec 31, 2026." />
      {{else if (eq tabId "checks")}}
        <Text @text="4 post-dated checks on file, next due Sep 1, 2026." />
      {{else if (eq tabId "maintenance")}}
        <Text @text="No open maintenance requests." />
      {{/if}}
    </Tabs>
  </template>
}
