import Component from '@glimmer/component';
import { action } from '@ember/object';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';

const DEFAULT_PER_PAGE_OPTIONS = [50, 100, 250];
const SIZES = ['xs', 'sm', 'lg'];

/**
 * @component Woven::Pagination
 * Pages through a long list: a range status, previous and next, page numbers and an optional per-page select.
 *
 * Up to seven pages are listed in full; past that the list shows the first page, the current page
 * with one neighbor on each side, and the last page, with ellipses between. The status reads
 * `start-end of total`, or `0 results` when the total is 0. Passing a per-page callback renders the
 * per-page select.
 *
 * @renders wu-pagination, wu-pagination-total, wu-pagination-list, wu-pagination-prev, wu-pagination-next, wu-pagination-ellipsis, wu-pagination-size, wu-btn, wu-select
 * @arg page {number} [1] - Current page, starting at 1
 * @arg perPage {number} [50] - Rows per page
 * @arg limit {number} [50] - Alias of `@perPage`; `@perPage` wins when both are given
 * @arg total {number} [0] - Total row count; drives the page list and the status
 * @arg perPageOptions {array} [[50, 100, 250]] - Choices in the per-page select
 * @arg size {xs | sm | lg} [sm] - Kit `sm` or `lg` on the nav and the per-page select; xs and unknown values render `sm`
 * @arg sm {boolean} [false] - Older spelling of `@size="sm"`; `@size` wins when both are given
 * @arg rangeOnly {boolean} [false] - Drops `of total` from the status, for hosts that print the count elsewhere
 * @callback onPageChange (page) - A page number, previous or next was chosen; never called for the current page
 * @callback onPerPageChange (perPage) - The per-page select changed, with the new number; passing it renders the select
 * @callback onLimitChange (limit) - Alias of `@onPerPageChange`; both are called when both are given
 * @callback onPrevious () - Replaces the previous step for controllers without a page model; not called on page 1
 * @callback onNext () - Replaces the next step; not called on the last page
 * @attribute ...attributes - Lands on the `nav` element
 * @state aria-current - `page` on the button of the current page
 * @state disabled - Set on previous on the first page and on next on the last page
 * @example hbs
 *   <Woven::Pagination @page={{this.page}} @limit={{this.limit}} @total={{this.total}} @onPageChange={{this.setPage}} />
 * @example hbs
 *   <Woven::Pagination
 *     @page={{this.page}}
 *     @perPage={{10}}
 *     @total={{this.total}}
 *     @perPageOptions={{array 10 20 30}}
 *     @onPageChange={{this.setPage}}
 *     @onPerPageChange={{this.setPerPage}}
 *   />
 * @example hbs
 *   <Woven::Pagination @page={{this.page}} @perPage={{10}} @total={{90}} @onPrevious={{this.previous}} @onNext={{this.next}} />
 * @since 1.0.0
 */
export default class WovenPaginationComponent extends Component {
  <template>
    {{! Block param is `entry`, avoids shadowing HTML elements. }}
    <nav class={{this.classes}} aria-label="Pagination" data-test-wu-pagination ...attributes>
      <span class="wu-pagination-total" data-test-wu-pagination-status>
        {{this.statusText}}
      </span>

      <ul class="wu-pagination-list">
        <li>
          <button
            type="button"
            class="wu-btn wu-pagination-prev"
            aria-label="Previous page"
            disabled={{this.disablePrevious}}
            data-test-wu-pagination-prev
            {{on "click" this.goToPrevious}}
          ></button>
        </li>

        {{#each this.pages key="@index" as |entry|}}
          {{#if (eq entry.type "ellipsis")}}
            <li>
              <span class="wu-pagination-ellipsis">&hellip;</span>
            </li>
          {{else}}
            <li>
              <button
                type="button"
                class="wu-btn"
                aria-current={{if entry.active "page" false}}
                data-test-wu-pagination-page={{entry.number}}
                {{on "click" (fn this.goToPage entry.number)}}
              >
                {{entry.number}}
              </button>
            </li>
          {{/if}}
        {{/each}}

        <li>
          <button
            type="button"
            class="wu-btn wu-pagination-next"
            aria-label="Next page"
            disabled={{this.disableNext}}
            data-test-wu-pagination-next
            {{on "click" this.goToNext}}
          ></button>
        </li>
      </ul>

      {{#if this.showPerPage}}
        <label class="wu-pagination-size">
          <select
            class="wu-select {{this.perPageSize}}"
            data-test-wu-pagination-select
            {{on "change" this.changePerPage}}
          >
            {{#each this.perPageOptions as |size|}}
              <option value={{size}} selected={{eq size this.perPage}}>{{size}}</option>
            {{/each}}
          </select>
          per page
        </label>
      {{/if}}
    </nav>
  </template>

  get perPageOptions() {
    return this.args.perPageOptions ?? DEFAULT_PER_PAGE_OPTIONS;
  }

  get showPerPage() {
    return Boolean(this.args.onPerPageChange || this.args.onLimitChange);
  }

  // @sm is the older spelling of @size="sm".
  get size() {
    if (SIZES.includes(this.args.size)) {
      return this.args.size;
    }
    return this.args.sm ? 'sm' : null;
  }

  get perPageSize() {
    return SIZE_MAP[this.size] ?? 'sm';
  }

  get classes() {
    return `wu-pagination ${SIZE_MAP[this.size] ?? 'sm'}`;
  }

  get page() {
    return Number(this.args.page) || 1;
  }

  get perPage() {
    return Number(this.args.perPage ?? this.args.limit) || 50;
  }

  get total() {
    return Number(this.args.total) || 0;
  }

  get totalPages() {
    return Math.max(1, Math.ceil(this.total / this.perPage));
  }

  get disablePrevious() {
    return this.page <= 1;
  }

  get disableNext() {
    return this.page >= this.totalPages;
  }

  // Compact list: first, last, current, one neighbor each side, ellipsis between.
  get pages() {
    const total = this.totalPages;
    const current = this.page;
    const items = [];

    if (total <= 7) {
      for (let n = 1; n <= total; n++) {
        items.push({ type: 'page', number: n, active: n === current });
      }
      return items;
    }

    const addPage = (n) =>
      items.push({ type: 'page', number: n, active: n === current });
    const addEllipsis = (key) => items.push({ type: 'ellipsis', key });

    addPage(1);

    if (current > 3) {
      addEllipsis('start');
    }

    const start = Math.max(2, current - 1);
    const end = Math.min(total - 1, current + 1);
    for (let n = start; n <= end; n++) {
      addPage(n);
    }

    if (current < total - 2) {
      addEllipsis('end');
    }

    addPage(total);

    return items;
  }

  // @rangeOnly drops the total for hosts that print the count elsewhere.
  get statusText() {
    if (!this.total) {
      return '0 results';
    }
    const start = (this.page - 1) * this.perPage + 1;
    const end = Math.min(this.page * this.perPage, this.total);
    if (this.args.rangeOnly) {
      return `${start}-${end}`;
    }
    return `${start}-${end} of ${this.total}`;
  }

  @action
  goToPage(page) {
    if (page === this.page) {
      return;
    }
    this.args.onPageChange?.(page);
  }

  // Own callbacks let a step-only controller work without a page-number model.
  @action
  goToPrevious() {
    if (this.page <= 1) {
      /* istanbul ignore next: previous is natively disabled on the first page */
      return;
    }
    if (this.args.onPrevious) {
      this.args.onPrevious();
      return;
    }
    this.goToPage(this.page - 1);
  }

  @action
  goToNext() {
    if (this.page >= this.totalPages) {
      /* istanbul ignore next: next is natively disabled on the last page */
      return;
    }
    if (this.args.onNext) {
      this.args.onNext();
      return;
    }
    this.goToPage(this.page + 1);
  }

  @action
  changePerPage(event) {
    const value = Number(event.target.value);
    if (!value) return;
    this.args.onPerPageChange?.(value);
    this.args.onLimitChange?.(value);
  }
}
