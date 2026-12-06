/**
 * @component Woven::BtnGroup
 * Lays out a run of buttons, either joined into one bar or spaced in a row.
 *
 * With `@attached` the kit `wu-btn-group` joins the buttons with shared borders; pass `@active`
 * on the selected `Woven::Button` for a toggle bar. Without it the buttons sit in a spaced inline
 * row from core utilities (`flex inline x-center gap-2`).
 *
 * @renders wu-btn-group
 * @arg attached {boolean} [false] - Kit `wu-btn-group`: one bar with shared borders; omit for a spaced row
 * @block default - The `Woven::Button` items
 * @attribute ...attributes - Lands on the group element
 * @example hbs
 *   <Woven::BtnGroup>
 *     <Woven::Button @text="Left" />
 *     <Woven::Button @text="Right" />
 *   </Woven::BtnGroup>
 * @example hbs
 *   <Woven::BtnGroup @attached={{true}}>
 *     <Woven::Button @text="Day" />
 *     <Woven::Button @active={{true}} @text="Week" />
 *     <Woven::Button @text="Month" />
 *   </Woven::BtnGroup>
 * @example hbs
 *   <Woven::BtnGroup @attached={{true}}>
 *     <Woven::Button @shape="square" @icon="caret-left" aria-label="Previous" />
 *     <Woven::Button @shape="square" @icon="caret-right" aria-label="Next" />
 *   </Woven::BtnGroup>
 * @since 1.0.0
 */
<template>
  <div
    class={{if @attached "wu-btn-group" "flex inline x-center gap-2"}}
    data-test-wu-btn-group
    ...attributes
  >
    {{yield}}
  </div>
</template>
