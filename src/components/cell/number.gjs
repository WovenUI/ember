import Component from '@glimmer/component';
import Empty from './empty.gjs';

export default class WovenCellNumberComponent extends Component {
  <template>
    {{#if this.isEmpty}}
      <Empty />
    {{else}}
      <span class="text-regular" data-test-wu-cell-number>{{this.formatted}}</span>
    {{/if}}
  </template>

  get number() {
    const { value } = this.args;
    if (value === null || value === undefined || value === '') return NaN;
    return Number(value);
  }

  get isEmpty() {
    return !Number.isFinite(this.number);
  }

  get formatted() {
    const locale =
      this.args.locale ||
      this.args.column?.cellArgs?.locale ||
      navigator.language;
    return new Intl.NumberFormat(locale, { maximumFractionDigits: 0 }).format(
      this.number,
    );
  }
}
