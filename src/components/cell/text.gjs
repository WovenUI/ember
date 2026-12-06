import { eq, or } from 'ember-truth-helpers';
import Empty from './empty.gjs';

<template>
  {{#if (or (eq @value null) (eq @value undefined) (eq @value ""))}}
    <Empty />
  {{else}}
    <span
      class="text-regular"
      title={{@value}}
      data-test-wu-cell-text
    >{{@value}}</span>
  {{/if}}
</template>
