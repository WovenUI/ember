import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class LongRangeExample extends Component {
  @tracked page = 3;

  @action
  setPage(page) {
    this.page = page;
  }

  <template>
    <Pagination
      @page={{this.page}}
      @perPage={{10}}
      @total={{240}}
      @onPageChange={{this.setPage}}
    />
  </template>
}
