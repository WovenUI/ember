import { eq } from 'ember-truth-helpers';

/**
 * @component Woven::FormActions
 * Lines up the buttons at the end of a form.
 *
 * The kit aligns the row at the start by default. The kit has no space-between modifier, so
 * `@align="between"` adds the core `flex between` utilities.
 *
 * @renders wu-form-actions
 * @arg align {end | between} - end adds the kit `trailing` modifier; between adds core `flex between`; other values keep the start alignment
 * @block default - The buttons
 * @attribute ...attributes - Lands on the `wu-form-actions` element
 * @example hbs
 *   <Woven::FormActions @align="end">
 *     <Woven::Button @text="Cancel" />
 *     <Woven::Button @variant="brand" @type="submit" @text="Save" />
 *   </Woven::FormActions>
 * @example hbs
 *   <Woven::FormActions @align="between">
 *     <Woven::Button @variant="ghost" @text="Delete" />
 *     <Woven::Button @variant="brand" @text="Save changes" />
 *   </Woven::FormActions>
 * @since 1.0.0
 */
<template>
  {{! The CSS kit has no space-between modifier; core's flex utilities cover @align="between". }}
  <div
    class="wu-form-actions{{if (eq @align 'end') ' trailing'}}{{if (eq @align 'between') ' flex between'}}"
    data-test-wu-form-actions
    ...attributes
  >
    {{yield}}
  </div>
</template>
