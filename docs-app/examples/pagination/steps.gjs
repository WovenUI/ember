import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class StepsExample extends Component {
  @tracked page = 1;

  @action
  previous() {
    this.page = Math.max(1, this.page - 1);
  }

  @action
  next() {
    this.page = Math.min(9, this.page + 1);
  }

  @action
  setPage(page) {
    this.page = page;
  }

  <template>
    <Pagination
      @page={{this.page}}
      @perPage={{10}}
      @total={{90}}
      @onPrevious={{this.previous}}
      @onNext={{this.next}}
      @onPageChange={{this.setPage}}
    />
  </template>
}
