import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class CenteredExample extends Component {
  @tracked page = 1;

  @action
  setPage(page) {
    this.page = page;
  }

  <template>
    <Pagination
      class="flex center"
      @page={{this.page}}
      @limit={{50}}
      @total={{430}}
      @onPageChange={{this.setPage}}
    />
  </template>
}
