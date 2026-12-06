import { eq } from 'ember-truth-helpers';

<template>
  {{! Kit wu-table-label: shown only in stacked table rows; `stackedLabel: false` on a column skips it. }}
  {{#unless (eq @column.stackedLabel false)}}
    <span class="wu-table-label">{{@column.name}}</span>
  {{/unless}}
</template>
