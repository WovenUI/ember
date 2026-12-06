import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class EmptyExample extends Component {
  @tracked page = 1;

  @action
  setPage(page) {
    this.page = page;
  }

  <template>
    <Pagination @page={{this.page}} @perPage={{50}} @total={{0}} @onPageChange={{this.setPage}} />
  </template>
}
