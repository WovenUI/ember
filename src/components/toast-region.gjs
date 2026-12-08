import Component from '@glimmer/component';
import { service } from '@ember/service';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';

const POSITIONS = ['top-start', 'top-end', 'bottom-start'];

// Service speaks in outcomes, kit speaks in variants; `error` is the only name that differs.
const VARIANTS = {
  success: 'success',
  warning: 'warning',
  error: 'danger',
  info: 'info',
};

/**
 * @component Woven::ToastRegion
 * Renders the toasts queued by the `notifications` service; mount it once in the application template.
 *
 * Renders the kit `wu-toast-region` with one `wu-toast` per entry of `notifications.toasts`, keyed by
 * id so a toast never replays its entry animation. The service type maps to the kit variant: error
 * renders danger, unknown types render info. Each toast shows its message in `wu-toast-title` and
 * has a kit `wu-toast-close` button, labeled "Dismiss", that calls `notifications.remove`. The
 * auto-dismiss timers pause while the pointer or keyboard focus is in the region and resume with the
 * time they had left once both leave.
 *
 * @renders wu-toast-region, wu-toast, wu-toast-title, wu-toast-close
 * @arg position {top-start | top-end | bottom-start | bottom-end} [bottom-end] - Kit corner modifier; bottom-end is the kit default and adds no class, as do unknown values
 * @attribute ...attributes - Lands on the `wu-toast-region` element
 * @state aria-live - "polite" on the region, with `role="log"`
 * @example hbs
 *   {{! app/templates/application.hbs, after the routed content }}
 *   <Woven::ToastRegion />
 * @example hbs
 *   <Woven::ToastRegion @position="top-end" />
 * @since 1.0.0
 */
export default class WovenToastRegionComponent extends Component {
  <template>
    <div
      class={{this.classes}}
      role="log"
      aria-live="polite"
      data-test-wu-toast-region
      ...attributes
      {{on "mouseenter" this.pause}}
      {{on "focusin" this.pause}}
      {{on "mouseleave" this.resume}}
      {{on "focusout" this.resume}}
    >
      {{! key="id": the getter remaps objects, without it every toast replays its entry animation. }}
      {{#each this.toasts key="id" as |toast|}}
        <div class={{toast.classes}} data-test-toast data-test-toast-type={{toast.type}}>
          <p class="wu-toast-title">{{toast.message}}</p>
          <button
            type="button"
            class="wu-toast-close"
            aria-label="Dismiss"
            data-test-toast-dismiss
            {{on "click" (fn this.dismiss toast.id)}}
          ></button>
        </div>
      {{/each}}
    </div>
  </template>

  @service notifications;

  get classes() {
    const parts = ['wu-toast-region'];

    // bottom-end is the kit default, so it has no class.
    if (POSITIONS.includes(this.args.position)) {
      parts.push(this.args.position);
    }

    return parts.join(' ');
  }

  get toasts() {
    return this.notifications.toasts.map((toast) => ({
      ...toast,
      classes: `wu-toast ${VARIANTS[toast.type] || 'info'}`,
    }));
  }

  @action
  pause() {
    this.notifications.pause();
  }

  @action
  resume(event) {
    const region = event.currentTarget;
    const stay =
      event.type === 'mouseleave'
        ? region.matches(':focus-within')
        : region.contains(event.relatedTarget) || region.matches(':hover');
    if (!stay) this.notifications.unpause();
  }

  @action
  dismiss(id, event) {
    const region = event.currentTarget.closest('.wu-toast-region');
    this.notifications.remove(id);
    // The removed button takes focus with it, so a keyboard dismiss leaves the region
    if (!region.matches(':hover')) this.notifications.unpause();
  }
}
