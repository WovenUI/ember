import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { cancelTask, runTask } from 'ember-lifeline';

// Logical only. TooltipHost resolves these to physical modifiers per `dir`.
const PLACEMENTS = [
  'top',
  'bottom',
  'start',
  'end',
  'top-start',
  'top-end',
  'bottom-start',
  'bottom-end',
];
const DEFAULT_PLACEMENT = 'top';
const OPEN_DELAY = 120;
const THEMES = ['light', 'dark'];

function normalizePlacement(raw) {
  const value = String(raw ?? '').trim().toLowerCase();
  if (!value) {
    return DEFAULT_PLACEMENT;
  }

  if (PLACEMENTS.includes(value)) {
    return value;
  }

  return DEFAULT_PLACEMENT;
}

export const TOOLTIP_ID = 'wu-tooltip-active';

/**
 * @service tooltip
 * Holds the one tooltip `Woven::TooltipHost` renders, read from a trigger's `data-tooltip` attributes.
 *
 * `show` waits 120ms, then reads `data-tooltip` (the text), `data-tooltip-position` (top, bottom,
 * start, end, top-start, top-end, bottom-start or bottom-end; anything else renders top) and
 * `data-tooltip-theme` (light or dark; anything else keeps the default), snapshots the trigger rectangle and sets the trigger's `aria-describedby`
 * to `wu-tooltip-active` unless it already has one. It watches `data-tooltip` for live text and
 * hides once the attribute is removed. The module also exports `TOOLTIP_ID`, that id.
 *
 * @method show (trigger) - Shows the trigger's tooltip after the delay; ignored for the current trigger or one without `data-tooltip`
 * @method hide () - Hides, cancels a pending show and removes the `aria-describedby` it wrote
 * @method isCurrentTrigger (element) => boolean - True while the element owns the visible or pending tooltip
 * @state content - Tracked tooltip text; null while hidden
 * @state placement - Tracked logical placement
 * @state theme - Tracked; "light" or "dark" from `data-tooltip-theme`, else null
 * @state anchor - Tracked `DOMRect` snapshot of the trigger
 * @state target - Tracked trigger element, from which the host picks its layer
 * @state isVisible - True while `content` is set
 * @state aria-describedby - Written on a trigger that has none, removed on hide
 * @example js
 *   this.tooltip.show(buttonElement);
 *   this.tooltip.hide();
 * @example hbs
 *   <Woven::Button @text="Hover me" data-tooltip="Default placement is top" />
 * @since 1.0.0
 */
export default class TooltipService extends Service {
  @tracked content = null;
  @tracked placement = DEFAULT_PLACEMENT;
  @tracked theme = null;
  @tracked anchor = null;
  // The trigger element, so TooltipHost can render into the layer nearest it.
  @tracked target = null;

  #trigger = null;
  #openTask = null;
  #ownsDescribedBy = false;
  #observer = null;

  get isVisible() {
    return this.content !== null;
  }

  show(trigger) {
    const content = trigger?.getAttribute('data-tooltip');
    if (!content || trigger === this.#trigger) {
      return;
    }

    this.#clearPending();
    this.#releaseTrigger();
    this.#trigger = trigger;

    this.#openTask = runTask(
      this,
      () => {
        if (this.#trigger !== trigger || !trigger.isConnected) {
          return;
        }

        const raw = trigger.getAttribute('data-tooltip-position');
        this.placement = normalizePlacement(raw);
        const theme = trigger.getAttribute('data-tooltip-theme');
        this.theme = THEMES.includes(theme) ? theme : null;
        this.anchor = trigger.getBoundingClientRect();
        this.target = trigger;
        this.content = content;

        if (!trigger.hasAttribute('aria-describedby')) {
          trigger.setAttribute('aria-describedby', TOOLTIP_ID);
          this.#ownsDescribedBy = true;
        }

        this.#observer = new MutationObserver(() => {
          const next = trigger.getAttribute('data-tooltip');
          if (next) {
            this.content = next;
          } else {
            this.hide();
          }
        });
        this.#observer.observe(trigger, {
          attributes: true,
          attributeFilter: ['data-tooltip'],
        });
      },
      OPEN_DELAY,
    );
  }

  // Called on every missed pointer move; guard avoids dirtying tracked state when unchanged.
  hide() {
    if (!this.#trigger && !this.#openTask && this.content === null) {
      return;
    }

    this.#clearPending();
    this.#releaseTrigger();
    this.content = null;
    this.anchor = null;
    this.target = null;
  }

  isCurrentTrigger(element) {
    return Boolean(element) && element === this.#trigger;
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.hide();
  }

  #clearPending() {
    if (this.#openTask) {
      cancelTask(this, this.#openTask);
      this.#openTask = null;
    }
  }

  #releaseTrigger() {
    this.#observer?.disconnect();
    this.#observer = null;
    if (this.#ownsDescribedBy) {
      this.#trigger?.removeAttribute('aria-describedby');
      this.#ownsDescribedBy = false;
    }
    this.#trigger = null;
  }
}
