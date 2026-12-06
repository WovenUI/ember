import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Textarea from '@wovenui/ember/components/textarea';

export default class TextareaExample extends Component {
  @tracked notes = 'Ground floor unit, river view, needs minor touch-up before listing.';

  @action
  update(value) {
    this.notes = value;
  }

  <template>
    <Textarea
      @value={{this.notes}}
      @rows={{4}}
      @placeholder="Unit notes"
      @onInput={{this.update}}
      aria-label="Unit notes"
    />
  </template>
}
