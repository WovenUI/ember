import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, fillIn, render, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

module('Integration | Component | pagination', function (hooks) {
  setupRenderingTest(hooks);

  test('it disables previous on the first page and next on the last page', async function (assert) {
    this.setProperties({
      page: '1',
      limit: '10',
      total: 25,
      onPrevious: () => {},
      onNext: () => {},
      onLimitChange: () => {},
    });

    await render(hbs`
      <Woven::Pagination
        @page={{this.page}}
        @limit={{this.limit}}
        @total={{this.total}}
        @onPrevious={{this.onPrevious}}
        @onNext={{this.onNext}}
        @onLimitChange={{this.onLimitChange}}
      />
    `);

    assert.dom('[data-test-wu-pagination-prev]').isDisabled();
    assert.dom('[data-test-wu-pagination-next]').isNotDisabled();

    this.set('page', '3');
    await settled();

    assert.dom('[data-test-wu-pagination-prev]').isNotDisabled();
    assert.dom('[data-test-wu-pagination-next]').isDisabled();
    assert.dom('[data-test-wu-pagination-status]').hasText('21-25 of 25');
  });

  test('it shows the current limit on the per-page select', async function (assert) {
    this.setProperties({
      page: 1,
      limit: '20',
      total: 100,
      onLimitChange: () => {},
      perPageOptions: [10, 20, 50],
    });

    await render(hbs`
      <Woven::Pagination
        @page={{this.page}}
        @limit={{this.limit}}
        @total={{this.total}}
        @perPageOptions={{this.perPageOptions}}
        @onLimitChange={{this.onLimitChange}}
      />
    `);

    assert.dom('[data-test-wu-pagination-select]').hasValue('20');
  });

  test('it reports the chosen per-page value as a number', async function (assert) {
    const calls = [];
    this.setProperties({
      onLimitChange: (value) => calls.push(value),
      perPageOptions: [10, 20, 50],
    });

    await render(hbs`
      <Woven::Pagination
        @page={{1}}
        @limit={{20}}
        @total={{100}}
        @perPageOptions={{this.perPageOptions}}
        @onLimitChange={{this.onLimitChange}}
      />
    `);

    await fillIn('[data-test-wu-pagination-select]', '50');

    assert.deepEqual(calls, [50]);
  });

  test('it falls back to 50 per page when @limit is missing', async function (assert) {
    this.setProperties({
      page: 1,
      total: 120,
      onLimitChange: () => {},
    });

    await render(hbs`
      <Woven::Pagination
        @page={{this.page}}
        @total={{this.total}}
        @onLimitChange={{this.onLimitChange}}
      />
    `);

    assert.dom('[data-test-wu-pagination-status]').hasText('1-50 of 120');
    assert.dom('[data-test-wu-pagination-select]').hasValue('50');
  });

  test('it prints the range only with @rangeOnly', async function (assert) {
    await render(
      hbs`<Woven::Pagination @page={{1}} @perPage={{50}} @total={{120}} @rangeOnly={{true}} />`,
    );
    assert.dom('[data-test-wu-pagination-status]').hasText('1-50');
  });

  test('it prints the range and total by default', async function (assert) {
    await render(
      hbs`<Woven::Pagination @page={{3}} @perPage={{50}} @total={{120}} />`,
    );
    assert.dom('[data-test-wu-pagination-status]').hasText('101-120 of 120');
  });

  test('@size sets the nav and per-page select modifier; xs folds into sm', async function (assert) {
    this.onPerPageChange = () => {};
    await render(hbs`
      <Woven::Pagination @total={{100}} @size="lg" @onPerPageChange={{this.onPerPageChange}} data-test-size="lg" />
      <Woven::Pagination @total={{100}} @size="xs" data-test-size="xs" />
    `);

    assert.dom('[data-test-size="lg"]').hasClass('lg').doesNotHaveClass('sm');
    assert.dom('[data-test-size="lg"] [data-test-wu-pagination-select]').hasClass('lg');
    assert.dom('[data-test-size="xs"]').hasClass('sm');
  });

  test('@sm renders sm and @size wins over it', async function (assert) {
    await render(hbs`
      <Woven::Pagination @total={{100}} @sm={{true}} data-test-size="sm" />
      <Woven::Pagination @total={{100}} @sm={{true}} @size="lg" data-test-size="both" />
    `);

    assert.dom('[data-test-size="sm"]').hasClass('sm');
    assert.dom('[data-test-size="both"]').hasClass('lg').doesNotHaveClass('sm');
  });

  test('@onPageChange reports the chosen page and skips the current page', async function (assert) {
    const calls = [];
    this.onPageChange = (page) => calls.push(page);
    await render(hbs`
      <Woven::Pagination @page={{2}} @perPage={{10}} @total={{50}} @onPageChange={{this.onPageChange}} />
    `);

    await click('[data-test-wu-pagination-page="4"]');
    await click('[data-test-wu-pagination-page="2"]');
    await click('[data-test-wu-pagination-next]');
    await click('[data-test-wu-pagination-prev]');

    assert.deepEqual(calls, [4, 3, 1]);
    assert.dom('[data-test-wu-pagination-page="2"]').hasAttribute('aria-current', 'page');
  });

  test('@onPerPageChange renders the select and reports the new number', async function (assert) {
    const calls = [];
    this.onPerPageChange = (value) => calls.push(value);
    await render(hbs`
      <Woven::Pagination @total={{300}} @onPerPageChange={{this.onPerPageChange}} />
    `);

    assert.dom('[data-test-wu-pagination-select] option').exists({ count: 3 });
    await fillIn('[data-test-wu-pagination-select]', '100');

    assert.deepEqual(calls, [100]);
  });

  const pageList = (element) =>
    Array.from(element.querySelectorAll('.wu-pagination-list li'))
      .slice(1, -1)
      .map((li) =>
        li.querySelector('.wu-pagination-ellipsis')
          ? '...'
          : li.textContent.trim(),
      );

  test('past seven pages the list keeps the first, the last and the current page with its neighbors', async function (assert) {
    this.page = 10;
    await render(hbs`
      <Woven::Pagination @page={{this.page}} @perPage={{10}} @total={{200}} />
    `);
    assert.deepEqual(pageList(this.element), ['1', '...', '9', '10', '11', '...', '20']);

    this.set('page', 1);
    await settled();
    assert.deepEqual(pageList(this.element), ['1', '2', '...', '20']);

    this.set('page', 20);
    await settled();
    assert.deepEqual(pageList(this.element), ['1', '...', '19', '20']);
  });

  test('a total of 0 reads 0 results', async function (assert) {
    await render(hbs`<Woven::Pagination @total={{0}} />`);

    assert.dom('[data-test-wu-pagination-status]').hasText('0 results');
  });

  test('@onPrevious and @onNext replace the page steps', async function (assert) {
    const calls = [];
    this.onPrevious = () => calls.push('previous');
    this.onNext = () => calls.push('next');
    this.onPageChange = (page) => calls.push(page);
    await render(hbs`
      <Woven::Pagination
        @page={{2}}
        @perPage={{10}}
        @total={{50}}
        @onPrevious={{this.onPrevious}}
        @onNext={{this.onNext}}
        @onPageChange={{this.onPageChange}}
      />
    `);

    await click('[data-test-wu-pagination-prev]');
    await click('[data-test-wu-pagination-next]');

    assert.deepEqual(calls, ['previous', 'next']);
  });
});
