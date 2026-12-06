import Component from '@glimmer/component';
import { get } from '@ember/object';
import { LinkTo } from '@ember/routing';
import { eq, or } from 'ember-truth-helpers';
import Empty from './empty.gjs';

export default class WovenCellLinkComponent extends Component {
  <template>
    {{! @route and @models (or @model) come direct, or from cellArgs (route, modelPaths, modelPath) and the row. }}
    {{#let
      (if
        (or (eq @value null) (eq @value undefined) (eq @value ""))
        (or @fallback @column.cellArgs.fallback)
        @value
      )
      as |text|
    }}
      {{#if (or (eq text null) (eq text undefined) (eq text ""))}}
        <Empty />
      {{else}}
        <LinkTo
          @route={{this.route}}
          @models={{this.models}}
          class="text-brand whitespace-nowrap"
          title={{text}}
          data-test-wu-cell-link
          ...attributes
        >{{text}}</LinkTo>
      {{/if}}
    {{/let}}
  </template>

  get route() {
    return this.args.route ?? this.args.column?.cellArgs?.route;
  }

  get models() {
    const { models, model, row, column } = this.args;
    if (models) return models;
    if (model !== undefined && model !== null) return [model];
    const paths = column?.cellArgs?.modelPaths;
    if (paths) return paths.map((path) => get(row, path));
    return [get(row ?? {}, column?.cellArgs?.modelPath ?? 'id')];
  }
}
