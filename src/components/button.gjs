import Component from '@glimmer/component';
import { action } from '@ember/object';
import { SIZE_MAP } from './-constants.js';
import { on } from '@ember/modifier';
import { LinkTo } from '@ember/routing';
import ButtonInner from './button-inner.gjs';

// success, warning and info have no kit equivalent. Exported so a split button's caret can match its primary.
export const VARIANT_CLASSES = {
  brand: 'brand',
  danger: 'danger',
  secondary: 'subtle',
  subtle: 'subtle',
  ghost: 'quiet',
  link: 'link',
};
const SHAPE_CLASSES = { circle: 'icon round', square: 'icon' };

/**
 * @component Woven::Button
 * Triggers an action, submits a form, or links to a route.
 *
 * Renders a native `button`, an `a` with `@href`, or a `LinkTo` with `@route`; all three share
 * the same inner layout. Loading puts the kit spinner in the icon slot and implies disabled.
 *
 * @renders wu-btn, wu-spinner
 * @arg variant {brand | danger | secondary | subtle | ghost | link} - Kit modifier: ghost renders `quiet`, secondary and subtle render `subtle`; success, warning, info and unknown values render the default look
 * @arg subtle {boolean} [false] - Adds the kit `subtle` modifier: with brand or danger a tinted fill and border
 * @arg size {xs | sm | md | lg | xl} [md] - Control height; xs renders `sm`, xl renders `lg`, md adds no modifier
 * @arg shape {square | circle} - Icon only: square renders `icon`, circle renders `icon round`; the label is dropped, so pass `aria-label`
 * @arg block {boolean} [false] - Full width through the core `w-full` utility
 * @arg active {boolean} - Sets `aria-pressed` for toggles, button mode only; not passed means no `aria-pressed`
 * @arg loading {boolean} [false] - Shows `wu-spinner sm` in the icon slot, sets `aria-busy` and disables the control
 * @arg disabled {boolean} [false] - Sets `disabled` on a button, `aria-disabled` and `tabindex="-1"` on a link, and blocks `@onClick` and link navigation
 * @arg icon {string} - Lowercase kebab case reads as a Phosphor icon name; anything else renders as a literal glyph
 * @arg iconPosition {start | end} [start] - Side of the label the icon renders on; ignored while loading
 * @arg text {string} - Label when no default block is given
 * @arg type {string} [button] - Native button type; pass `submit` inside a form
 * @arg route {string} - Renders a `LinkTo` to this route instead of a button
 * @arg model {any} - Single dynamic segment for `@route`
 * @arg models {array} - Dynamic segments for `@route`; wins over `@model`
 * @arg query {object} [{}] - Query params for `@route`
 * @arg href {string} - Renders an `a` instead of a button; `@route` wins when both are given
 * @callback onClick (event) - Called on click unless disabled or loading; button mode only, route and href modes navigate
 * @block default - Label content; wins over `@text`
 * @block icon - Replaces the built-in icon; the loading spinner still takes its place while `@loading` is set
 * @attribute ...attributes - Lands on the rendered `button`, `a` or `LinkTo`
 * @example hbs
 *   <Woven::Button @variant="brand" @text="Save" />
 * @example hbs
 *   <Woven::Button @variant="danger" @subtle={{true}} @icon="trash" @text="Delete" />
 * @example hbs
 *   <Woven::Button @shape="square" @icon="plus" aria-label="Add" />
 * @example hbs
 *   <Woven::Button @route="contacts.detail" @model={{contact.id}} @text="Open contact" />
 * @since 1.0.0
 */
export default class WovenButtonComponent extends Component {
  <template>
    {{! @route renders LinkTo, @href an anchor, else a button; all share button-inner. }}
    {{#if @route}}
      <LinkTo
        @route={{@route}}
        @models={{this.linkModels}}
        @query={{this.linkQuery}}
        @disabled={{this.isDisabled}}
        class={{this.classes}}
        aria-busy={{this.ariaBusy}}
        aria-disabled={{this.ariaDisabled}}
        tabindex={{if this.isDisabled "-1"}}
        data-test-wu-button
        ...attributes
      >
        <ButtonInner
          @btn={{this}}
          @hasBlock={{has-block}}
          @hasIconBlock={{has-block "icon"}}
          @text={{@text}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:default>{{yield}}</:default>
        </ButtonInner>
      </LinkTo>
    {{else if @href}}
      {{! An anchor with href is a link, which supports aria-disabled; the rule cannot see a dynamic href. }}
      {{! template-lint-disable no-unsupported-role-attributes }}
      <a
        href={{@href}}
        class={{this.classes}}
        aria-busy={{this.ariaBusy}}
        aria-disabled={{this.ariaDisabled}}
        tabindex={{if this.isDisabled "-1"}}
        data-test-wu-button
        {{on "click" this.onLinkClick}}
        ...attributes
      >
        <ButtonInner
          @btn={{this}}
          @hasBlock={{has-block}}
          @hasIconBlock={{has-block "icon"}}
          @text={{@text}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:default>{{yield}}</:default>
        </ButtonInner>
      </a>
    {{else}}
      <button
        type={{this.type}}
        class={{this.classes}}
        disabled={{this.isDisabled}}
        aria-pressed={{this.ariaPressed}}
        aria-busy={{this.ariaBusy}}
        data-test-wu-button
        {{on "click" this.onClick}}
        ...attributes
      >
        <ButtonInner
          @btn={{this}}
          @hasBlock={{has-block}}
          @hasIconBlock={{has-block "icon"}}
          @text={{@text}}
        >
          <:icon>{{yield to="icon"}}</:icon>
          <:default>{{yield}}</:default>
        </ButtonInner>
      </button>
    {{/if}}
  </template>

  get classes() {
    const parts = new Set(['wu-btn']);
    const variant = VARIANT_CLASSES[this.args.variant];
    const size = SIZE_MAP[this.args.size];
    const shape = SHAPE_CLASSES[this.args.shape];

    if (variant) parts.add(variant);
    if (size) parts.add(size);
    if (shape) parts.add(shape);
    if (this.args.subtle) parts.add('subtle');
    if (this.args.block) parts.add('w-full');

    return [...parts].join(' ');
  }

  // Undefined when @active is not passed, so plain buttons carry no toggle state; buttons only.
  get ariaPressed() {
    if (this.args.active === undefined) return undefined;
    return this.args.active ? 'true' : 'false';
  }

  get ariaBusy() {
    return this.args.loading ? 'true' : undefined;
  }

  // Anchors cannot be disabled natively; aria-disabled carries the state.
  get ariaDisabled() {
    return this.isDisabled ? 'true' : undefined;
  }

  get isDisabled() {
    return Boolean(this.args.disabled || this.args.loading);
  }

  get iconName() {
    return this.args.icon;
  }

  get isLoading() {
    return Boolean(this.args.loading);
  }

  get hasIcon() {
    return Boolean(this.iconName) || this.isLoading;
  }

  // Lowercase kebab reads as a Phosphor name; anything else is a literal glyph.
  get isPhosphorIcon() {
    return /^[a-z0-9-]+$/.test(this.iconName ?? '');
  }

  get iconAtEnd() {
    return this.args.iconPosition === 'end' && !this.args.loading;
  }

  get isIconOnly() {
    return Boolean(SHAPE_CLASSES[this.args.shape]);
  }

  get type() {
    return this.args.type || 'button';
  }

  get linkModels() {
    if (this.args.models) return this.args.models;
    return this.args.model === undefined ? [] : [this.args.model];
  }

  get linkQuery() {
    return this.args.query ?? {};
  }

  @action
  onClick(event) {
    if (this.isDisabled) {
      return;
    }
    this.args.onClick?.(event);
  }

  // A link has no native disabled state, so a disabled anchor cancels its own navigation.
  @action
  onLinkClick(event) {
    if (this.isDisabled) {
      event.preventDefault();
    }
  }
}
