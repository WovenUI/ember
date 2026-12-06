import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Pagination from '@wovenui/ember/components/pagination';

export default class BasicExample extends Component {
  @tracked page = 1;
  @tracked limit = 50;

  total = 430;

  @action
  setPage(page) {
    this.page = page;
  }

  <template>
    <Pagination
      @page={{this.page}}
      @limit={{this.limit}}
      @total={{this.total}}
      @onPageChange={{this.setPage}}
    />
  </template>
}
