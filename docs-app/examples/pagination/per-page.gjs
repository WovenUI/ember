import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class PerPageExample extends Component {
  @tracked page = 1;
  @tracked limit = 50;

  total = 430;

  @action
  setPage(page) {
    this.page = page;
  }

  @action
  setLimit(limit) {
    this.limit = limit;
    this.page = 1;
  }

  <template>
    <Pagination
      @page={{this.page}}
      @limit={{this.limit}}
      @total={{this.total}}
      @onPageChange={{this.setPage}}
      @onLimitChange={{this.setLimit}}
    />
  </template>
}
