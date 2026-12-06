import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Topbar from '@wovenui/ember/components/topbar';

export default class TopbarExample extends Component {
  @tracked toggleCount = 0;

  @action
  toggleSidebar() {
    this.toggleCount += 1;
  }

  <template>
    <Topbar @onToggle={{this.toggleSidebar}} @userName="Jane Doe" @userRole="Admin">
      <:brand>
        <span class="wu-title sm">UI Kit</span>
      </:brand>
      <:actions>
        <span class="wu-text sm muted">Toggled {{this.toggleCount}} times</span>
        <Button @size="xs" @text="Action" />
      </:actions>
    </Topbar>
  </template>
}
