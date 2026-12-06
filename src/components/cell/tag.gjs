import { eq, or } from 'ember-truth-helpers';
import Tag from '../tag.gjs';
import Empty from './empty.gjs';

<template>
  {{#let
    (or @label @value) (or @variant @column.cellArgs.variant)
    as |label variant|
  }}
    {{#if (or (eq label null) (eq label undefined) (eq label ""))}}
      <Empty />
    {{else}}
      <Tag @variant={{variant}} class="max-w-full" data-test-wu-cell-tag>
        <span class="overflow-label" title={{label}}>{{label}}</span>
      </Tag>
    {{/if}}
  {{/let}}
</template>
