import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { eq, fn } from '@ember/helper';
import Button from '@wovenui/ember/components/button';
import ListItem from '@wovenui/ember/components/list-item';

export default class ListItemExample extends Component {
  @tracked selectedId = 'unit-204';

  units = [
    { id: 'unit-204', name: 'Unit 204, Riverside Tower', tenant: 'Carlos Rivera', rent: '$8,500/mo' },
    { id: 'unit-512', name: 'Unit 512, City Views', tenant: 'Aiko Tanaka', rent: '$11,200/mo' },
    { id: 'unit-118', name: 'Unit 118, Maple Residence', tenant: 'Vacant', rent: '$6,900/mo' },
  ];

  @action
  select(id) {
    this.selectedId = id;
  }

  <template>
    {{#each this.units as |unit|}}
      <ListItem>
        <:main>
          <div>
            <p class="wu-text sm">{{unit.name}}</p>
            <p class="wu-text sm muted">{{unit.tenant}} · {{unit.rent}}</p>
          </div>
        </:main>
        <:actions>
          <Button
            @variant={{if (eq this.selectedId unit.id) "brand"}}
            @size="sm"
            @text={{if (eq this.selectedId unit.id) "Selected" "Select"}}
            @onClick={{fn this.select unit.id}}
          />
        </:actions>
      </ListItem>
    {{/each}}
  </template>
}
