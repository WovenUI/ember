import Modifier from 'ember-modifier';
import { registerDestructor } from '@ember/destroyable';
import { runTask, cancelTask } from 'ember-lifeline';

// Enter and leave transitions driven by an `open` flag, all as run-loop tasks so
// `settled()` awaits every step. The reveal forces a style flush first, which
// commits the closed position as the transition's start point without a frame.
// `durationFrom()` returns the element whose transition the leave waits for.
/**
 * @modifier dialog-transition
 * Sequences the enter and leave of a dialog from an `open` flag, so the kit transition plays both ways.
 *
 * Place it on an always rendered marker element beside the dialog. Every step is a run loop task,
 * so `settled()` in tests awaits the whole sequence; each run cancels the steps still pending from
 * the previous one. Opening calls `onOpen` on the next task to mount the dialog, then, after a
 * forced style flush that commits the closed state as the transition start, `onVisible` to open
 * it. Closing calls `onHide`, then `onHidden` after the computed `transition-duration` of the
 * element from `durationFrom`, or of the marker. A false flag on first render also runs the leave
 * steps.
 *
 * @arg open {boolean} - Positional: true runs the enter steps, false the leave steps
 * @arg durationFrom {function} - Returns the element whose `transition-duration` times `onHidden`; a missing or disconnected element falls back to the marker
 * @callback onOpen () - Enter, first task: mount the dialog
 * @callback onVisible () - Enter, the task after mount: open the dialog
 * @callback onHide () - Leave, first task: close the dialog so the kit animates it out
 * @callback onHidden () - Leave, after the transition duration: unmount
 * @example hbs
 *   <span
 *     hidden
 *     {{dialog-transition @open onOpen=this.onOpen onVisible=this.onVisible onHide=this.onHide onHidden=this.onHidden durationFrom=this.getDialogElement}}
 *   ></span>
 *   {{#if this.isMounted}}
 *     <dialog class="wu-drawer" {{dialog this.isVisible onClose=this.onClose}}>...</dialog>
 *   {{/if}}
 * @example js
 *   @tracked isMounted = false;
 *   @tracked isVisible = false;
 *
 *   onOpen = () => (this.isMounted = true);
 *   onVisible = () => (this.isVisible = true);
 *   onHide = () => (this.isVisible = false);
 *   onHidden = () => (this.isMounted = false);
 *   getDialogElement = () => this.dialogElement;
 * @since 1.0.0
 */
export default class DialogTransitionModifier extends Modifier {
  openTask = null;
  revealTask = null;
  hideTask = null;
  hideTimer = null;

  constructor(owner, args) {
    super(owner, args);
    registerDestructor(this, () => this.clearPending());
  }

  modify(element, [open], named) {
    this.clearPending();
    const { onOpen, onVisible, onHide, onHidden, durationFrom } = named;

    if (open) {
      this.openTask = runTask(
        this,
        () => {
          this.openTask = null;
          onOpen?.();
          // Runs after the mount has rendered.
          this.revealTask = runTask(
            this,
            () => {
              this.revealTask = null;
              void element.offsetWidth;
              onVisible?.();
            },
            0,
          );
        },
        0,
      );
      return;
    }

    this.hideTask = runTask(
      this,
      () => {
        this.hideTask = null;
        onHide?.();
        const from = durationFrom?.();
        const target = from?.isConnected ? from : element;
        const duration =
          parseFloat(getComputedStyle(target).transitionDuration) || 0;
        this.hideTimer = runTask(
          this,
          () => {
            this.hideTimer = null;
            onHidden?.();
          },
          duration * 1000,
        );
      },
      0,
    );
  }

  clearPending() {
    for (const key of ['openTask', 'revealTask', 'hideTask', 'hideTimer']) {
      if (this[key] !== null) {
        cancelTask(this, this[key]);
        this[key] = null;
      }
    }
  }
}
