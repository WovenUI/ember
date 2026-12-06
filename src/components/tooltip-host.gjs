import Component from '@glimmer/component';
import { service } from '@ember/service';
import { htmlSafe } from '@ember/template';
import { TOOLTIP_ID } from '../services/tooltip';
import tooltipFit from '../modifiers/tooltip-fit.js';

const GAP = 8;
const EDGE = 8;
const FLIP_MARGIN = 64;
const MAX_WIDTH = 260; // core --wu-tooltip--WidthLarge, the kit's --wu-tooltip--MaxWidth
const ARROW_LEAD = 16; // core: arrow center 16px from the box corner

// Physical modifier per logical placement, as [ltr, rtl].
const PHYSICAL = {
  start: ['left', 'right'],
  end: ['right', 'left'],
  'top-start': ['top-left', 'top-right'],
  'top-end': ['top-right', 'top-left'],
  'bottom-start': ['bottom-left', 'bottom-right'],
  'bottom-end': ['bottom-right', 'bottom-left'],
};
// Width a side-placed tooltip needs before it flips to the other side.
const SIDE_ROOM = 260;

/**
 * @component Woven::TooltipHost
 * Shows the one tooltip for every `data-tooltip` trigger on the page; mount it once in the application template.
 *
 * Installs delegated document listeners: pointer over and focus show the tooltip of the nearest
 * `[data-tooltip]` through the `tooltip` service; pointer out, focus out, a touch elsewhere, scroll
 * and resize hide it; Escape hides it and is canceled only while one shows, so the same key does
 * not also close a dialog. While visible it renders one `wu-tooltip` element with a
 * `wu-tooltip-arrow`, both styled in `styles/tooltip.scss`, into the layer nearest the trigger
 * (`layer.elementFor`), with the id `wu-tooltip-active`. The logical `data-tooltip-position`
 * resolves to a physical `m-{side}` class for the document direction, then flips when there is no
 * room. `data-tooltip-theme` set to light or dark fixes the theme: the element gets that `data-theme`
 * and `m-surface`, so it keeps the surface colors of that theme on any page; without it the
 * tooltip is the inverse of the page. The `tooltip-fit` modifier keeps it in the viewport.
 *
 * @attribute ...attributes - Lands on the rendered `wu-tooltip` element
 * @state role - "tooltip" on the rendered element, whose id is the trigger's `aria-describedby`
 * @example hbs
 *   {{! app/templates/application.hbs, after the routed content }}
 *   <Woven::TooltipHost />
 * @example hbs
 *   <Woven::Button @icon="plugs" @shape="square" aria-label="Re-pair" data-tooltip="Re-pair device" />
 * @example hbs
 *   <Woven::Button @text="Light" data-tooltip="Always a light tooltip" data-tooltip-position="bottom-start" data-tooltip-theme="light" />
 * @since 1.0.0
 */
export default class WovenTooltipHostComponent extends Component {
  <template>
    {{#if this.tooltip.isVisible}}
      {{#in-element this.layerElement insertBefore=null}}
        <div
          id={{this.tooltipId}}
          class={{this.classes}}
          data-theme={{this.tooltip.theme}}
          style={{this.style}}
          {{tooltipFit this.tooltip.anchor this.tooltip.content this.resolvedPlacement}}
          role="tooltip"
          data-test-wu-tooltip
          ...attributes
        >
          {{this.tooltip.content}}
          <span class="wu-tooltip-arrow" aria-hidden="true"></span>
        </div>
      {{/in-element}}
    {{/if}}
  </template>

  @service tooltip;
  @service layer;

  tooltipId = TOOLTIP_ID;

  constructor() {
    super(...arguments);

    this.onPointerOver = (event) => {
      const trigger = event.target?.closest?.('[data-tooltip]');
      if (trigger) {
        this.tooltip.show(trigger);
      } else {
        this.tooltip.hide();
      }
    };

    this.onPointerOut = (event) => {
      const trigger = event.target?.closest?.('[data-tooltip]');
      if (trigger && !trigger.contains(event.relatedTarget)) {
        this.tooltip.hide();
      }
    };

    this.onFocusIn = (event) => {
      const trigger = event.target?.closest?.('[data-tooltip]');
      if (trigger) {
        this.tooltip.show(trigger);
      }
    };

    this.onFocusOut = (event) => {
      const trigger = event.target?.closest?.('[data-tooltip]');
      if (this.tooltip.isCurrentTrigger(trigger)) {
        this.tooltip.hide();
      }
    };

    // Canceled only while a tooltip shows, so the same Escape does not also close a dialog.
    this.onKeydown = (event) => {
      if (event.key === 'Escape' && this.tooltip.isVisible) {
        event.preventDefault();
        this.tooltip.hide();
      }
    };

    this.onViewportChange = () => {
      if (this.tooltip.isVisible) {
        this.tooltip.hide();
      }
    };

    // Touch fires no mouseout, so a tap elsewhere is what dismisses it.
    this.onTouchStart = (event) => {
      if (!event.target?.closest?.('[data-tooltip]')) {
        this.tooltip.hide();
      }
    };

    document.addEventListener('mouseover', this.onPointerOver, {
      passive: true,
    });
    document.addEventListener('touchstart', this.onTouchStart, {
      passive: true,
    });
    document.addEventListener('mouseout', this.onPointerOut, { passive: true });
    document.addEventListener('focusin', this.onFocusIn, { passive: true });
    document.addEventListener('focusout', this.onFocusOut, { passive: true });
    document.addEventListener('keydown', this.onKeydown);
    window.addEventListener('scroll', this.onViewportChange, {
      capture: true,
      passive: true,
    });
    window.addEventListener('resize', this.onViewportChange, { passive: true });
  }

  willDestroy() {
    super.willDestroy(...arguments);
    document.removeEventListener('mouseover', this.onPointerOver);
    document.removeEventListener('touchstart', this.onTouchStart);
    document.removeEventListener('mouseout', this.onPointerOut);
    document.removeEventListener('focusin', this.onFocusIn);
    document.removeEventListener('focusout', this.onFocusOut);
    document.removeEventListener('keydown', this.onKeydown);
    window.removeEventListener('scroll', this.onViewportChange, true);
    window.removeEventListener('resize', this.onViewportChange);
  }

  // Inside an open dialog the tooltip must render in that dialog's layer, or it is inert.
  get layerElement() {
    return this.layer.elementFor(this.tooltip.target);
  }

  get isRtl() {
    return document.documentElement.dir === 'rtl';
  }

  // A side placement with no room flips to the other side, so the hint never
  // has to be slid on top of the control it describes.
  #flipSide(side, rect) {
    if (!rect) return side;
    const roomLeft = rect.left >= SIDE_ROOM;
    const roomRight = rect.right <= window.innerWidth - SIDE_ROOM;
    // Neither side fits, as on a phone: use the block axis instead.
    if (!roomLeft && !roomRight) {
      return rect.top < window.innerHeight / 2 ? 'bottom' : 'top';
    }
    if (side === 'left' && !roomLeft) return 'right';
    if (side === 'right' && !roomRight) return 'left';
    return side;
  }

  get resolvedPlacement() {
    const rect = this.tooltip.anchor;
    const pair = PHYSICAL[this.tooltip.placement];
    const placement = pair
      ? pair[this.isRtl ? 1 : 0]
      : this.tooltip.placement;

    if (!rect) {
      return placement;
    }

    if (placement === 'left' || placement === 'right') {
      return this.#flipSide(placement, rect);
    }

    return this.#flipCorner(this.#flipVertical(placement, rect), rect);
  }

  // A `top` box grows upward, so it flips only when the trigger sits near the top edge.
  #flipVertical(placement, rect) {
    if (placement.startsWith('top') && rect.top < FLIP_MARGIN) {
      return placement.replace('top', 'bottom');
    }
    if (
      placement.startsWith('bottom') &&
      rect.bottom > window.innerHeight - FLIP_MARGIN
    ) {
      return placement.replace('bottom', 'top');
    }
    return placement;
  }

  // Leading edge of the panel, placed so the arrow lands just inside the trigger's leading edge.
  #cornerAnchor(rect, extendsRight) {
    const lead = Math.min(ARROW_LEAD, rect.width / 2);
    return extendsRight
      ? rect.right - lead - ARROW_LEAD
      : rect.left + lead + ARROW_LEAD;
  }

  // `-left` extends leftward from the trigger, so it is the one that overflows on the left.
  #flipCorner(placement, rect) {
    const fitsLeftward = this.#cornerAnchor(rect, false) - MAX_WIDTH >= EDGE;
    const fitsRightward =
      this.#cornerAnchor(rect, true) + MAX_WIDTH <= window.innerWidth - EDGE;

    if (placement.endsWith('-left') && !fitsLeftward && fitsRightward) {
      return placement.replace('-left', '-right');
    }
    if (placement.endsWith('-right') && !fitsRightward && fitsLeftward) {
      return placement.replace('-right', '-left');
    }
    return placement;
  }

  get classes() {
    const parts = ['wu-tooltip', `m-${this.resolvedPlacement}`];
    if (this.tooltip.theme) {
      parts.push('m-surface');
    }
    return parts.join(' ');
  }

  get style() {
    const rect = this.tooltip.anchor;
    if (!rect) {
      return htmlSafe('');
    }

    const centerX = Math.min(
      Math.max(rect.left + rect.width / 2, EDGE),
      window.innerWidth - EDGE,
    );
    const centerY = rect.top + rect.height / 2;

    switch (this.resolvedPlacement) {
      case 'top-left':
        return htmlSafe(
          `left:${this.#cornerAnchor(rect, false)}px;top:${rect.top - GAP}px;`,
        );
      case 'top-right':
        return htmlSafe(
          `left:${this.#cornerAnchor(rect, true)}px;top:${rect.top - GAP}px;`,
        );
      case 'bottom-left':
        return htmlSafe(
          `left:${this.#cornerAnchor(rect, false)}px;top:${rect.bottom + GAP}px;`,
        );
      case 'bottom-right':
        return htmlSafe(
          `left:${this.#cornerAnchor(rect, true)}px;top:${rect.bottom + GAP}px;`,
        );
      case 'bottom':
        return htmlSafe(`left:${centerX}px;top:${rect.bottom + GAP}px;`);
      case 'left':
        return htmlSafe(
          `right:${window.innerWidth - rect.left + GAP}px;top:${centerY}px;`,
        );
      case 'right':
        return htmlSafe(`left:${rect.right + GAP}px;top:${centerY}px;`);
      default:
        return htmlSafe(
          `left:${centerX}px;bottom:${window.innerHeight - rect.top + GAP}px;`,
        );
    }
  }
}
