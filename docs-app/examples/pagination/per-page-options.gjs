import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { array } from '@ember/helper';
import Pagination from '@wovenui/ember/components/pagination';

export default class PerPageOptionsExample extends Component {
  @tracked page = 2;

  total = 87;

  @action
  setPage(page) {
    this.page = page;
  }

  @action
  setLimit() {
    this.page = 1;
  }

  <template>
    <Pagination
      @page={{this.page}}
      @perPage={{10}}
      @total={{this.total}}
      @perPageOptions={{array 10 20 30}}
      @onPageChange={{this.setPage}}
      @onPerPageChange={{this.setLimit}}
      @size="sm"
    />
  </template>
}
