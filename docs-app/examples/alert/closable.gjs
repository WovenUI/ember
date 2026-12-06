import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Alert from '@wovenui/ember/components/alert';
import Button from '@wovenui/ember/components/button';

export default class ClosableExample extends Component {
  @tracked dismissed = false;

  @action
  dismiss() {
    this.dismissed = true;
  }

  @action
  reset() {
    this.dismissed = false;
  }

  <template>
    {{#if this.dismissed}}
      <div class="woven-row">
        <span class="wu-text sm muted">Danger alert dismissed.</span>
        <Button
          @variant="link"
          @size="sm"
          @text="Reset"
          @onClick={{this.reset}}
          data-test-woven-alert-reset
        />
      </div>
    {{else}}
      <Alert
        @variant="danger"
        @title="Maintenance overdue"
        @description="Unit 118, Maple Residence has an unresolved AC repair ticket open for 9 days."
        @closable={{true}}
        @onClose={{this.dismiss}}
      />
    {{/if}}
  </template>
}
