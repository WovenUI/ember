import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Drawer from '@wovenui/ember/components/drawer';
import Dropdown from '@wovenui/ember/components/dropdown';
import Field from '@wovenui/ember/components/field';
import Popover from '@wovenui/ember/components/popover';
import Text from '@wovenui/ember/components/text';

const areaOptions = [
  { value: 'south-congress', label: 'South Congress', group: 'Austin' },
  { value: 'downtown', label: 'Downtown Austin', group: 'Austin' },
  { value: 'zilker', label: 'Zilker', group: 'Austin' },
  { value: 'bondi', label: 'Bondi Beach', group: 'Sydney' },
  { value: 'surry-hills', label: 'Surry Hills', group: 'Sydney' },
];

export default class BasicExample extends Component {
  @tracked open = false;
  @tracked area;
  @tracked closedCount = 0;

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    this.open = false;
  }

  // Fires after the leave transition; the place to reset form state.
  @action
  afterClosed() {
    this.closedCount += 1;
    this.area = undefined;
  }

  @action
  pickArea(value) {
    this.area = value;
  }

  <template>
    <Button @text="Open drawer" @onClick={{this.show}} />
    <span class="wu-text sm muted">Closed {{this.closedCount}} times (counted after the leave transition).</span>
    <Drawer
      @open={{this.open}}
      @title="Unit filters"
      @placement="end"
      @size="md"
      @onClose={{this.close}}
      @onClosed={{this.afterClosed}}
    >
      <:body>
        <Text @text="Filter units by region, status, and rent range." />
        <Field @label="Area" @tooltip="Opens in a native popover inside the drawer, above it in the top layer.">
          <Dropdown
            @options={{areaOptions}}
            @value={{this.area}}
            @onSelect={{this.pickArea}}
            @align="start"
            @placeholder="Any area"
            @ariaLabel="Area"
          />
        </Field>
        <Popover @title="Rent range">
          <:trigger as |toggle isOpen|>
            <Button @text="Rent help" @onClick={{toggle}} aria-expanded={{if isOpen "true" "false"}} />
          </:trigger>
          <:body>
            <Text @size="sm" @text="Escape closes this popover and leaves the drawer open." />
          </:body>
        </Popover>
      </:body>
      <:footer>
        <Button @text="Close" @onClick={{this.close}} />
      </:footer>
    </Drawer>
  </template>
}
