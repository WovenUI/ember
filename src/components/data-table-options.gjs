import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import Popover from './popover.gjs';
import Button from './button.gjs';
import Checkbox from './checkbox.gjs';
import Icon from './icon.gjs';

<template>
  {{! Column picker for Woven::DataTable; rendered by the table, not used on its own. }}
  <Popover @title="Columns" @placement="bottom" @align="end">
    <:trigger as |toggle|>
      <Button
        @variant="subtle"
        @size={{if @size @size "md"}}
        @icon="sliders-horizontal"
        @onClick={{toggle}}
        data-test-data-table-options
      >Table options</Button>
    </:trigger>
    <:body>
      <div class="data-table-options" data-test-data-table-columns>
        {{#each @columns key="key" as |option|}}
          <Checkbox
            class="wu-dropdown-item"
            @label={{option.name}}
            @checked={{option.visible}}
            @onChange={{fn @onToggle option.key}}
            data-test-data-table-column-toggle={{option.key}}
          />
        {{/each}}
      </div>
      {{#if @onReset}}
        <hr class="wu-dropdown-separator" />
        <button
          type="button"
          class="wu-dropdown-item"
          data-test-data-table-reset
          {{on "click" @onReset}}
        >
          <span class="wu-dropdown-icon" aria-hidden="true"><Icon
              @icon="arrow-counter-clockwise"
            /></span>
          <span class="wu-dropdown-label">Reset columns</span>
        </button>
      {{/if}}
    </:body>
  </Popover>
</template>
