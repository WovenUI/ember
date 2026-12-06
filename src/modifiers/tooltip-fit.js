import Modifier from 'ember-modifier';

// Keeps the tooltip inside the viewport: slides the box back in at an edge and
// shifts the arrow the other way so it still points at the trigger.
const EDGE = 8;
const ARROW_INSET = 12;

/**
 * @modifier tooltip-fit
 * Keeps the tooltip element inside the viewport and its arrow pointing at the trigger.
 *
 * Runs on insert and whenever a positional argument changes. It measures the element unshifted,
 * caps `max-inline-size` to the viewport width minus 16px when wider, then slides the box back
 * inside an 8px edge and shifts the arrow the opposite way, its center never closer than 12px to
 * the end of the box. Used by `Woven::TooltipHost`.
 *
 * @arg anchor {DOMRect} - Positional, first: the trigger rectangle; only re-runs the modifier
 * @arg content {string} - Positional, second: the tooltip text; only re-runs the modifier
 * @arg placement {top | bottom | left | right | top-left | top-right | bottom-left | bottom-right} - Positional, third: the resolved physical side; left and right shift the arrow vertically, the others horizontally
 * @state --wu-tooltip--ShiftX - Inline px slide on the horizontal axis; `--wu-tooltip--ShiftY` is the same on the vertical axis
 * @state --wu-tooltip--ArrowShiftX - Inline px counter-shift of the arrow; `--wu-tooltip--ArrowShiftY` on the vertical axis
 * @state max-inline-size - Inline cap, set only while the element is wider than the viewport minus 16px
 * @example hbs
 *   <div
 *     class={{this.classes}}
 *     style={{this.style}}
 *     role="tooltip"
 *     {{tooltip-fit this.tooltip.anchor this.tooltip.content this.resolvedPlacement}}
 *   >
 *     {{this.tooltip.content}}
 *     <span class="wu-tooltip-arrow" aria-hidden="true"></span>
 *   </div>
 * @example hbs
 *   <div class="wu-tooltip m-top" {{tooltip-fit this.rect this.text "top"}}>
 *     {{this.text}}
 *     <span class="wu-tooltip-arrow" aria-hidden="true"></span>
 *   </div>
 * @since 1.0.0
 */
export default class TooltipFitModifier extends Modifier {
  modify(element, [, , placement]) {
    const edge = EDGE;

    // Measure unshifted, otherwise each run compounds the previous shift.
    element.style.setProperty('--wu-tooltip--ShiftX', '0px');
    element.style.setProperty('--wu-tooltip--ShiftY', '0px');
    element.style.setProperty('--wu-tooltip--ArrowShiftX', '0px');
    element.style.setProperty('--wu-tooltip--ArrowShiftY', '0px');
    element.style.removeProperty('max-inline-size');

    const available = window.innerWidth - edge * 2;
    if (element.getBoundingClientRect().width > available) {
      element.style.maxInlineSize = `${available}px`;
    }

    const rect = element.getBoundingClientRect();
    let shiftX = 0;
    let shiftY = 0;

    if (rect.left < edge) {
      shiftX = edge - rect.left;
    } else if (rect.right > window.innerWidth - edge) {
      shiftX = window.innerWidth - edge - rect.right;
    }

    if (rect.top < edge) {
      shiftY = edge - rect.top;
    } else if (rect.bottom > window.innerHeight - edge) {
      shiftY = window.innerHeight - edge - rect.bottom;
    }

    if (!shiftX && !shiftY) return;

    element.style.setProperty('--wu-tooltip--ShiftX', `${shiftX}px`);
    element.style.setProperty('--wu-tooltip--ShiftY', `${shiftY}px`);

    // The arrow travels back, but never past the rounded corner.
    const horizontal = placement === 'left' || placement === 'right';
    const limit = Math.max(
      0,
      (horizontal ? rect.height : rect.width) / 2 - ARROW_INSET,
    );
    const clamp = (value) => Math.max(-limit, Math.min(limit, -value));
    element.style.setProperty(
      '--wu-tooltip--ArrowShiftX',
      `${horizontal ? 0 : clamp(shiftX)}px`,
    );
    element.style.setProperty(
      '--wu-tooltip--ArrowShiftY',
      `${horizontal ? clamp(shiftY) : 0}px`,
    );
  }
}
