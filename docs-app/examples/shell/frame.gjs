import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import Button from '@wovenui/ember/components/button';
import Sidebar from '@wovenui/ember/components/sidebar';
import SidebarLink from '@wovenui/ember/components/sidebar-link';
import Topbar from '@wovenui/ember/components/topbar';

export default class ShellFrame extends Component {
  @tracked collapsed = false;
  @tracked open = false;
  @tracked active = 'units';

  links = [
    { id: 'units', icon: '▤', label: 'Units' },
    { id: 'leases', icon: '▥', label: 'Leases' },
    { id: 'tenants', icon: '☺', label: 'Tenants' },
  ];

  @action
  toggleCollapsed() {
    this.collapsed = !this.collapsed;
  }

  @action
  toggleOpen() {
    this.open = !this.open;
  }

  @action
  closeSidebar() {
    this.open = false;
  }

  @action
  pick(id) {
    this.active = id;
    this.open = false;
  }

  <template>
    <div class="woven-shell-demo">
      <Sidebar
        @label="Demo"
        @collapsed={{this.collapsed}}
        @animated={{true}}
        @open={{this.open}}
        @dismissible={{true}}
        @onDismiss={{this.closeSidebar}}
        @brandTitle="WovenUI"
        @brandSubtitle="Ember kit"
      >
        <:default>
          <div class="wu-sidebar-section">
            <p class="wu-sidebar-heading">Property</p>
            <ul class="wu-sidebar-list">
              {{#each this.links as |link|}}
                <li>
                  <SidebarLink
                    @icon={{link.icon}}
                    @label={{link.label}}
                    @active={{eq this.active link.id}}
                    @onClick={{fn this.pick link.id}}
                  />
                </li>
              {{/each}}
            </ul>
          </div>
        </:default>
        <:footer>
          <span class="wu-text sm muted">{{this.links.length}} pages</span>
        </:footer>
      </Sidebar>
      <div class="woven-shell-demo__main">
        <Topbar @brand="Property" @onToggle={{this.toggleOpen}} />
        <p class="woven-shell-demo__body wu-text sm muted">Current page: {{this.active}}</p>
      </div>
    </div>
    <div class="flex wrap x-center gap-3">
      <Button @size="sm" @text="Toggle the collapsed rail" @onClick={{this.toggleCollapsed}} />
      <Button @size="sm" @text="Toggle mobile sidebar" @onClick={{this.toggleOpen}} />
      <span class="wu-text sm muted">Collapsed: {{this.collapsed}}, open: {{this.open}}</span>
    </div>
  </template>
}
