import { LinkTo } from '@ember/routing';
import { or } from 'ember-truth-helpers';
import { version } from '../../../package.json';

// Foot of a docs page, as Starlight's footer on wovenui.com: previous and next pages, then the source links.
const SOURCE = [
  { label: 'Ember on GitHub', href: 'https://github.com/WovenUI/ember' },
  { label: 'Components on GitHub', href: 'https://github.com/WovenUI/components' },
  { label: '@wovenui/ember', href: 'https://www.npmjs.com/package/@wovenui/ember' },
  { label: '@wovenui/components', href: 'https://www.npmjs.com/package/@wovenui/components' },
];

<template>
  <footer class="docs-footer">
    {{#if (or @previous @next)}}
      <nav class="pagination-links" aria-label="Pages">
        {{#if @previous}}
          <LinkTo @route={{@previous.route}} rel="prev">
            <span>Previous</span>
            <span class="link-title">{{@previous.label}}</span>
          </LinkTo>
        {{/if}}
        {{#if @next}}
          <LinkTo @route={{@next.route}} rel="next">
            <span>Next</span>
            <span class="link-title">{{@next.label}}</span>
          </LinkTo>
        {{/if}}
      </nav>
    {{/if}}
    <nav class="docs-source-links" aria-label="Source">
      <span>Ember {{version}}</span>
      {{#each SOURCE as |link|}}
        <a href={{link.href}}>{{link.label}}</a>
      {{/each}}
    </nav>
  </footer>
</template>
