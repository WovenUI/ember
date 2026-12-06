/**
 * @component Woven::InfoRow
 * Shows one label and value pair on a line, for summaries inside a card or panel.
 *
 * The label leads and the value trails. Add the kit `total` modifier through `class` for a
 * summary line: a strong line above, regular label text and a larger value.
 *
 * @renders wu-info-row, wu-info-row-label, wu-info-row-value
 * @arg label {string} - Leading label, kit `wu-info-row-label`
 * @arg value {string} - Trailing value, kit `wu-info-row-value`, when no block is given
 * @block default - Value content, for badges or links instead of plain text; replaces `@value`
 * @attribute ...attributes - Lands on the `wu-info-row` element
 * @example hbs
 *   <Woven::Card @title="Lease Summary">
 *     <Woven::InfoRow @label="Tenant" @value="Carlos Rivera" />
 *     <Woven::InfoRow @label="Rent" @value="$8,500/mo" />
 *   </Woven::Card>
 * @example hbs
 *   <Woven::InfoRow @label="Lease ends">
 *     <Woven::Badge @variant="warning" @text="42 days left" />
 *   </Woven::InfoRow>
 * @example hbs
 *   <Woven::InfoRow @label="Total" @value="$129,600" class="total" />
 * @since 1.0.0
 */
<template>
  <div class="wu-info-row" data-test-wu-info-row ...attributes>
    <span class="wu-info-row-label" data-test-wu-info-row-label>{{@label}}</span>
    <span class="wu-info-row-value" data-test-wu-info-row-value>
      {{#if (has-block)}}{{yield}}{{else}}{{@value}}{{/if}}
    </span>
  </div>
</template>
