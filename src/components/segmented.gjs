import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import { SIZE_MAP } from './-constants.js';
import { formatCount } from './-count.js';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import Icon from './icon.gjs';

// `count` on an option renders a badge grouped for `@locale`; give it to every option of a set or to none.
/**
 * @component Woven::Segmented
 * Picks one option, or several, from a short row of segments.
 *
 * Single mode renders native radios sharing one name in a `radiogroup`; `@multiple` renders native
 * checkboxes in a `group` and the value is an array. Arrow keys, Home and End move between
 * enabled segments, following the reading direction: single mode moves the value with focus,
 * multiple mode moves focus only, so Space toggles. Without `@value` the component keeps its own
 * state; single mode starts on the first enabled option, multiple mode with none raised. Icons and labels sit in `wu-segmented-icon` and
 * `wu-segmented-label` spans, which only this package sets; an option `count` renders a `wu-badge`.
 *
 * @renders wu-segmented, wu-segmented-item, wu-segmented-input, wu-badge
 * @arg options {array} [[]] - Objects with `id` (or `value`), `label`, and optional `icon` (Phosphor name), `count` and `disabled`
 * @arg value {string | array} - Controlled value: one id, or an array of ids with `@multiple`; omit for uncontrolled mode
 * @arg multiple {boolean} [false] - Several segments can be raised at once; the value is an array
 * @arg size {xs | sm | lg | xl} - Kit `sm` or `lg`; xs renders `sm`, xl renders `lg`
 * @arg iconOnly {boolean} [false] - Labels get `sr-only`; each segment keeps its label as a `title`
 * @arg fit {boolean} [false] - Kit `fit` modifier: each segment as wide as its label instead of equal widths
 * @arg fill {boolean} [false] - Adds the core `w-full` utility so segments split the width; otherwise the control sizes to its content, also under a flex parent
 * @arg locale {string} - Locale for grouping option counts; defaults to the browser language
 * @callback onChange (value, option) - Single mode: the chosen id; multiple mode: the next array of ids; the option object second
 * @block icon - Yields the option; replaces the Phosphor icon drawn from `option.icon`
 * @attribute ...attributes - Lands on the `wu-segmented` element
 * @state role - `radiogroup` in single mode, `group` in multiple mode
 * @example hbs
 *   <Woven::Segmented @options={{this.views}} @value={{this.view}} @onChange={{this.setView}} />
 * @example hbs
 *   <Woven::Segmented @options={{this.views}} @value={{this.view}} @onChange={{this.setView}} @iconOnly={{true}} />
 * @example hbs
 *   <Woven::Segmented @options={{this.amenities}} @value={{this.selected}} @onChange={{this.setSelected}} @multiple={{true}} />
 * @since 1.0.0
 */
export default class WovenSegmentedComponent extends Component {
  <template>
    {{! Block param is `option`, safe (not an HTML element name). }}
    <div
      class={{this.classes}}
      role={{if this.multiple "group" "radiogroup"}}
      data-test-wu-segmented
      {{didInsert this.registerRoot}}
      {{on "keydown" this.handleKeydown}}
      ...attributes
    >
      {{#each this.options key="id" as |option|}}
        <label
          class="wu-segmented-item gap-2"
          title={{if @iconOnly option.label}}
          data-test-wu-segmented-item={{option.id}}
        >
          <input
            type={{if this.multiple "checkbox" "radio"}}
            class="wu-segmented-input"
            name={{this.name}}
            value={{option.id}}
            checked={{option.active}}
            disabled={{option.disabled}}
            data-segment-id={{option.id}}
            {{on "change" (fn this.select option)}}
          />
          {{#if (has-block "icon")}}
            <span class="wu-segmented-icon" aria-hidden="true">
              {{yield option to="icon"}}
            </span>
          {{else if option.icon}}
            <span class="wu-segmented-icon" aria-hidden="true">
              <Icon @icon={{option.icon}} />
            </span>
          {{/if}}
          <span
            class="wu-segmented-label{{if @iconOnly ' sr-only'}}"
          >{{option.label}}</span>
          {{#if option.countLabel}}
            <span
              class="wu-badge"
              data-test-wu-segmented-count={{option.id}}
            >{{option.countLabel}}</span>
          {{/if}}
        </label>
      {{/each}}
    </div>
  </template>

  @tracked internalValue = undefined;

  rootElement = null;

  name = `wu-segmented-${guidFor(this)}`;

  get multiple() {
    return Boolean(this.args.multiple);
  }

  // Controlled when @value is passed; multiple mode holds an array value.
  get currentValue() {
    const value =
      this.args.value !== undefined ? this.args.value : this.internalValue;
    if (this.multiple) {
      return Array.isArray(value) ? value : [];
    }
    return value ?? this.enabledOptions[0]?.id;
  }

  get enabledOptions() {
    return this.normalized.filter((option) => !option.disabled);
  }

  // Accepts `id` or `value` as the key so it drops into either existing convention.
  get normalized() {
    return (this.args.options || []).map((option) => ({
      ...option,
      id: option.id ?? option.value,
    }));
  }

  get options() {
    const current = this.currentValue;
    return this.normalized.map((option) => ({
      ...option,
      countLabel: formatCount(option.count, this.args.locale),
      active: this.multiple
        ? current.includes(option.id)
        : option.id === current,
    }));
  }

  // The CSS kit has no fill modifier; core's `w-full` stretches the grid, `self-start` stops a flex parent stretching it.
  get classes() {
    const parts = ['wu-segmented'];
    if (SIZE_MAP[this.args.size]) {
      parts.push(SIZE_MAP[this.args.size]);
    }
    if (this.args.fit) {
      parts.push('fit');
    }
    parts.push(this.args.fill ? 'w-full' : 'self-start');
    return parts.join(' ');
  }

  @action
  registerRoot(element) {
    this.rootElement = element;
  }

  @action
  select(option) {
    if (option.disabled) {
      /* istanbul ignore next: a disabled option input cannot fire change and keyboard moves skip it */
      return;
    }

    if (this.multiple) {
      const current = this.currentValue;
      const next = current.includes(option.id)
        ? current.filter((id) => id !== option.id)
        : [...current, option.id];
      this.internalValue = next;
      this.args.onChange?.(next, option);
      return;
    }

    this.internalValue = option.id;
    this.args.onChange?.(option.id, option);
  }

  @action
  handleKeydown(event) {
    const enabled = this.enabledOptions;
    if (!enabled.length) {
      return;
    }

    if (!['ArrowRight', 'ArrowLeft', 'Home', 'End'].includes(event.key)) {
      return;
    }

    event.preventDefault();

    // Multiple mode has no "current": arrows walk from the focused segment.
    const focused = this.rootElement?.querySelector(
      '.wu-segmented-input:focus',
    );
    const focusedId = focused?.getAttribute('data-segment-id');
    const from = this.multiple ? focusedId : this.currentValue;
    const currentIndex = enabled.findIndex(
      (option) => String(option.id) === String(from),
    );

    // Arrows follow the reading direction.
    const rtl = document.documentElement.dir === 'rtl';
    const forwardKey = rtl ? 'ArrowLeft' : 'ArrowRight';
    const backwardKey = rtl ? 'ArrowRight' : 'ArrowLeft';

    let nextIndex = currentIndex;
    if (event.key === forwardKey) {
      nextIndex = (currentIndex + 1) % enabled.length;
    } else if (event.key === backwardKey) {
      nextIndex = (currentIndex - 1 + enabled.length) % enabled.length;
    } else if (event.key === 'Home') {
      nextIndex = 0;
    } else if (event.key === 'End') {
      nextIndex = enabled.length - 1;
    }

    const next = enabled[nextIndex];
    // Single-select moves the value with focus; multi-select only moves focus, so Space can toggle.
    if (!this.multiple) {
      this.select(next);
    }
    this.rootElement?.querySelector(`[data-segment-id="${next.id}"]`)?.focus();
  }
}
