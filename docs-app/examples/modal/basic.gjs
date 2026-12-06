import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Button from '@wovenui/ember/components/button';
import Modal from '@wovenui/ember/components/modal';
import Text from '@wovenui/ember/components/text';

export default class BasicExample extends Component {
  @tracked open = false;

  @action
  show() {
    this.open = true;
  }

  @action
  close() {
    this.open = false;
  }

  <template>
    <Button @text="Open modal" @onClick={{this.show}} />
    <Modal
      @open={{this.open}}
      @title="Cancel lease?"
      @subtitle="Unit 1204, Riverside Tower"
      @size="md"
      @onClose={{this.close}}
    >
      <:body>
        <Text @text="This will end the lease for Carlos Rivera effective today. Post-dated checks on file will need to be voided manually." />
      </:body>
      <:footer>
        <Button @text="Keep lease" @onClick={{this.close}} />
        <Button @text="Cancel lease" @variant="danger" @onClick={{this.close}} />
      </:footer>
    </Modal>
  </template>
}
