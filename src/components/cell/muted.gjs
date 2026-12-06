import { eq, or } from 'ember-truth-helpers';
import Empty from './empty.gjs';

<template>
  {{#if (or (eq @value null) (eq @value undefined) (eq @value ""))}}
    <Empty />
  {{else}}
    <span
      class="text-muted"
      title={{@value}}
      data-test-wu-cell-muted
    >{{@value}}</span>
  {{/if}}
</template>
