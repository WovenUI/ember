import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import Badge from '@wovenui/ember/components/badge';
import Sidebar from '@wovenui/ember/components/sidebar';
import SidebarLink from '@wovenui/ember/components/sidebar-link';

export default class SidebarLinks extends Component {
  @tracked active = 'units';

  @action
  pick(id) {
    this.active = id;
  }

  <template>
    <div class="woven-shell-demo">
      <Sidebar @label="Sidebar link demo">
        <ul class="wu-sidebar-list">
          <li>
            <SidebarLink @icon="▤" @label="Units" @active={{eq this.active "units"}} @onClick={{fn this.pick "units"}} />
          </li>
          <li>
            <details class="wu-sidebar-group" open>
              <summary class="wu-sidebar-toggle">Properties</summary>
              <ul class="wu-sidebar-list">
                <li>
                  <SidebarLink @icon="▥" @label="Leases" @active={{eq this.active "leases"}} @onClick={{fn this.pick "leases"}} />
                </li>
              </ul>
            </details>
          </li>
          <li>
            <SidebarLink @icon="☰" @active={{eq this.active "requests"}} @onClick={{fn this.pick "requests"}}>
              Requests <Badge @count={{true}} @variant="danger" @value={{3}} />
            </SidebarLink>
          </li>
        </ul>
      </Sidebar>
    </div>
  </template>
}
