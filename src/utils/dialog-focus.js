import { macroCondition, isTesting } from '@embroider/macros';

/**
 * @util dialog-focus
 * Focus trap, focus restore and scroll lock shared by every modal dialog; `isTopmostDialog` tells app code whether its dialog is the one on top (for keyboard shortcuts inside a modal).
 *
 * Keeps a module stack of open dialogs, oldest first. The first open saves the body `overflow` and
 * sets it to hidden; the last release restores it. Only the topmost dialog traps Tab, with a capture
 * listener on the document that also pulls focus back from outside. Dialogs removed without
 * releasing are swept from the stack. Positive `tabindex` inside a dialog is not supported: tab
 * order is document order.
 *
 * @method openDialog (element) => release - Locks scroll, pushes the dialog and traps Tab; the returned function releases once and restores focus to the opener, else to `main` or the body, unless focus already moved elsewhere
 * @method focusFirstControl (element) - Focuses the first visible focusable control that is not read only and not a `wu-modal-close`, `wu-drawer-close` or `wu-field-help`; else the first focusable; else the dialog
 * @method isTopmostDialog (element) => boolean - Whether this dialog owns Escape and the Tab trap
 * @method resetDialogStateForTesting () - Clears the module stack between tests; compiled out of production builds
 * @state overflow - Body `overflow` is hidden while any dialog is open
 * @example js
 *   import { openDialog, focusFirstControl } from '@wovenui/ember/utils/dialog-focus';
 *
 *   const release = openDialog(dialogElement);
 *   focusFirstControl(dialogElement);
 *   // on close
 *   release();
 * @example js
 *   import { openDialog, isTopmostDialog } from '@wovenui/ember/utils/dialog-focus';
 *
 *   const releaseOuter = openDialog(outer);
 *   const releaseInner = openDialog(inner);
 *   isTopmostDialog(inner); // true: the inner dialog owns Escape and Tab
 *   releaseInner();
 *   releaseOuter(); // the last release unlocks the page scroll
 * @since 1.0.0
 */
// Focus trap, focus restore and scroll lock for Woven::Modal and Woven::Drawer.
// Positive `tabindex` inside a dialog is not supported: tab order is document order.

const FOCUSABLE = [
  'button:not([disabled])',
  '[href]',
  'input:not([disabled]):not([type="hidden"])',
  'select:not([disabled])',
  'textarea:not([disabled])',
  '[tabindex]:not([tabindex="-1"])',
].join(', ');

// Both come before the first control in the markup, and neither is worth focusing.
const NOT_FIRST_FOCUS = [
  'wu-modal-close',
  'wu-drawer-close',
  'wu-field-help',
];

// Open dialogs, oldest first: holds the scroll lock and decides who owns Escape.
const openDialogs = [];
let overflowBeforeLock = '';
// Listener teardown only: a sweep must not re-enter the stack or move focus.
const detachByElement = new WeakMap();

function forgetDetached() {
  let removed = false;
  for (let i = openDialogs.length - 1; i >= 0; i -= 1) {
    const element = openDialogs[i];
    if (element.isConnected) continue;
    openDialogs.splice(i, 1);
    removed = true;
    detachByElement.get(element)?.();
  }
  // The sweep can drop the last holder of the lock; nothing else restores it.
  if (removed && openDialogs.length === 0) {
    document.body.style.overflow = overflowBeforeLock;
  }
}

function lockScroll(element) {
  if (openDialogs.length === 0) {
    overflowBeforeLock = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
  }
  openDialogs.push(element);
}

function unlockScroll(element) {
  const index = openDialogs.indexOf(element);
  if (index !== -1) {
    openDialogs.splice(index, 1);
  }
  // A dialog removed without releasing must not hold the page scroll forever.
  forgetDetached();
  if (openDialogs.length === 0) {
    document.body.style.overflow = overflowBeforeLock;
  }
}

export function isTopmostDialog(element) {
  forgetDetached();
  return openDialogs[openDialogs.length - 1] === element;
}

function visibleFocusable(element) {
  return Array.from(element.querySelectorAll(FOCUSABLE)).filter((el) => {
    if (el === document.activeElement) return true;
    // No `checkOpacity`: a dialog is still fading in when its first control is focused.
    if (typeof el.checkVisibility === 'function') {
      // Both spellings: `checkVisibilityCSS` is the Chromium name for `visibilityProperty`.
      return el.checkVisibility({
        visibilityProperty: true,
        checkVisibilityCSS: true,
      });
    }
    const rect = el.getBoundingClientRect();
    return rect.width > 0 || rect.height > 0;
  });
}

// A read-only control can be focused but not edited, so it is not worth focusing first.
function isReadOnly(el) {
  return el.readOnly === true || el.getAttribute('aria-readonly') === 'true';
}

function firstMeaningful(element) {
  const items = visibleFocusable(element);
  const preferred = items.find(
    (el) =>
      !NOT_FIRST_FOCUS.some((skip) => el.classList.contains(skip)) &&
      !isReadOnly(el),
  );
  return preferred || items[0] || element;
}

export function openDialog(element) {
  const previouslyFocused = document.activeElement;
  lockScroll(element);

  // On the document in capture, so focus that escaped the dialog is pulled back.
  const onKeydown = (event) => {
    if (event.key !== 'Tab') return;
    if (!isTopmostDialog(element)) return;
    const items = visibleFocusable(element);
    if (!items.length) {
      event.preventDefault();
      element.focus();
      return;
    }
    const first = items[0];
    const last = items[items.length - 1];
    const active = document.activeElement;
    const outside = !element.contains(active);
    if (event.shiftKey && (active === first || outside)) {
      event.preventDefault();
      last.focus();
    } else if (!event.shiftKey && (active === last || outside)) {
      event.preventDefault();
      first.focus();
    }
  };

  document.addEventListener('keydown', onKeydown, true);
  detachByElement.set(element, () =>
    document.removeEventListener('keydown', onKeydown, true),
  );

  let released = false;
  return function releaseDialog() {
    if (released) return;
    released = true;
    document.removeEventListener('keydown', onKeydown, true);
    unlockScroll(element);
    // Another dialog may hold focus by now; leave it alone.
    const active = document.activeElement;
    const focusMovedOn =
      active && active !== document.body && !element.contains(active);
    if (focusMovedOn) return;
    // A trigger re-rendered away would otherwise drop focus to <body>.
    const target =
      previouslyFocused?.isConnected &&
      typeof previouslyFocused.focus === 'function'
        ? previouslyFocused
        : document.querySelector('main') || document.body;
    target.focus?.();
  };
}

export function focusFirstControl(element) {
  firstMeaningful(element).focus();
}

// Tests share one page across modules; this clears the module state. Compiled
// out of a production build by the macro.
export function resetDialogStateForTesting() {
  if (macroCondition(isTesting())) {
    openDialogs
      .splice(0)
      .forEach((element) => detachByElement.get(element)?.());
    document.body.style.overflow = overflowBeforeLock;
    overflowBeforeLock = '';
  }
}
