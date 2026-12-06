/**
 * @component Woven::ListItem
 * One row with main content and trailing actions, for lists built from your own items.
 *
 * Renders a `div` with the kit `wu-list-item` class and core `flex`, so the core child classes
 * apply and the actions trail at the end. The `main` slot is a growing flex row
 * (core `flex x-center gap-3 grow`) rather than the kit's column body, so leading content and
 * text sit side by side. Each slot renders only when its block is given.
 *
 * @renders wu-list-item
 * @block main - Primary content in a growing flex row
 * @block actions - Trailing controls in a flex row
 * @attribute ...attributes - Lands on the `wu-list-item` element
 * @example hbs
 *   {{#each this.units as |unit|}}
 *     <Woven::ListItem>
 *       <:main>
 *         <div>
 *           <p class="wu-text sm">{{unit.name}}</p>
 *           <p class="wu-text sm muted">{{unit.tenant}}</p>
 *         </div>
 *       </:main>
 *       <:actions>
 *         <Woven::Button @size="sm" @text="Select" @onClick={{fn this.select unit.id}} />
 *       </:actions>
 *     </Woven::ListItem>
 *   {{/each}}
 * @example hbs
 *   <Woven::ListItem>
 *     <:main><Woven::Avatar @initials="SU" /> Sample User</:main>
 *   </Woven::ListItem>
 * @since 1.0.0
 */
<template>
  {{! The main slot holds leading content and text side by side, so it is a growing row, not the kit's column body. }}
  <div class="wu-list-item flex" data-test-wu-list-item ...attributes>
    {{#if (has-block "main")}}
      <div class="flex x-center gap-3 grow min-w-0p" data-test-wu-list-item-main>
        {{yield to="main"}}
      </div>
    {{/if}}

    {{#if (has-block "actions")}}
      <div class="flex x-center gap-2" data-test-wu-list-item-actions>
        {{yield to="actions"}}
      </div>
    {{/if}}
  </div>
</template>
