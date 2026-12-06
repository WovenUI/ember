# @wovenui/ember conventions

Read this, then `src/components/button.gjs` and `src/components/input.gjs`, before writing a component. Those two are the reference. Match them.

## Component files

- One strict-mode `.gjs` file per component under `src/components/`. No `.hbs`, no separate `.js`.
- Doc block above the class, `<template>` first in the class body, getters and actions after it.
- Explicit imports for everything the template uses: helpers, modifiers and sibling components. Import siblings with the extension: `import InputControl from './input-control.gjs';`.
- Private modules start with a dash (`-constants.js`, `-field-status.js`). They are shared code, not components, and carry no doc block.
- `import Component from '@glimmer/component'`. `@tracked` for internal state, `@action` for handlers.
- Optional callbacks: `this.args.onFoo?.(value)`. Never assume they exist.
- Keep comments short: say why, not what.

## Class getter

Class strings are built in a getter, never inline in the template. Whitelist every variant and size against a constant array and fall back silently: a typo renders the default, never an unstyled element.

```js
import { VARIANTS } from './-constants.js';

get classes() {
  const parts = ['wu-badge'];
  if (VARIANTS.includes(this.args.variant)) parts.push(this.args.variant);
  if (this.args.solid) parts.push('solid');
  return parts.join(' ');
}
```

- Coerce boolean args with `Boolean(...)` when the result drives a class.
- No inline `style` except genuinely dynamic values (a progress width, an avatar URL).

## Root element and test hooks

- `...attributes` on the root element, always, and placed last so callers can override.
- `data-test-wu-<name>` on the root and on every interactive child (`data-test-wu-button`).

## Classes and styles

- Component classes come from `@wovenui/components` only. Read `node_modules/@wovenui/components/dist/llms-full.txt` for names: root `wu-<name>`, bare compound modifiers (`wu-btn brand sm`), parts `wu-<name>-<part>`, state in attributes. Role words are `brand`, `success`, `danger`, `warning`, `info`, never `primary`.
- The kit's own styles live in `styles/` (entry `styles/index.scss`) and use the BEM mixins in `styles/mixins/`. Read the file you are wrapping for its class names.
- Never invent a class. If the style you need does not exist, stop and report it.
- SCSS uses logical properties only (`inset-inline-*`, `margin-inline-*`, `text-align: start`). `[dir="rtl"] &` is the override idiom for transforms and keyframes, which stay physical.

## Doc blocks

`scripts/build-docs.mjs` reads the doc block of every file in `src/{components,services,modifiers,utils}` and writes `docs-app/generated/components.json`, `llms-full.txt` and the README component list. A malformed block fails the build.

- The block opens with the kind and name (`@component Woven::Badge`), then a one-line summary and optional paragraphs.
- Tags: `@renders` (comma list of `wu-` classes), `@arg name {type} [default] - text`, `@callback name (args) => result - text`, `@block name - text`, `@attribute name - text`, `@state name - text`, `@method name (args) - text`, `@example hbs` or `@example js` followed by indented code, and `@since x.y.z` once.
- No em dash or arrow characters; the script rejects them.
- Run `pnpm docs` after changing a block.

## Shared mechanisms

Each exists once. Never build a second one.

- **Tooltips.** Add `data-tooltip="..."` to any element; `data-tooltip-position` (`top`, `bottom`, `start`, `end`) and `data-tooltip-theme` (`light`, `dark`) are optional. `Woven::TooltipHost`, mounted once, renders one element only while a tooltip shows and sets `aria-describedby` itself. Never write `role="tooltip"` on a trigger. Add `aria-label` only when the trigger has no accessible name. Wrap a disabled trigger in a `<span>` that carries the attribute.
- **Anchored layer.** Menus and popovers render into `Woven::LayerHost` with `{{#in-element this.layer.element insertBefore=null}}` while open, positioned by the `anchor` modifier. Click-outside checks the root and the panel, Escape stops propagation, `close()` returns focus to the trigger. Tests select the panel from `document`.
- **Dialogs and toasts** go through `Woven::DialogHost` and `Woven::ToastRegion` with their services.
- **Icons.** `Woven::Icon` wraps the Phosphor web font, which the host loads. A caller-controlled icon takes a named `:icon` block; `@icon="name"` stays the default path and `@loading` wins over the block.

## Right-to-left

The kit runs under `<html dir="rtl">` with no per-use changes. Center an element smaller than its box with `inset: 0; margin: auto`, never a logical inset plus `translateX(-50%)`. Horizontal arrow keys read `document.documentElement.dir`. Glyphs named left or right get `flip-rtl` from `Woven::Icon`. Data that stays left to right (phone, number, email, URL inputs, code, capped counts such as `99+`) is pinned with `dir="ltr"` or `<bdi>`. Check every change on the docs app with the direction switch, in both directions.

## Validation

`Woven::Field` owns the wiring between a control, its label and its message.

- `@status` is `error`, `warning` or `success`; `@invalid` and `@valid` are aliases. Unknown values render no status. An argument on the control wins over the Field around it.
- The Field writes `aria-invalid`, `aria-describedby`, `aria-required` and `data-wu-field-status` onto the control. Styles key on `[aria-invalid="true"]`, never on a class alone.
- Radio and checkbox sets use `Woven::FieldGroup` (`<fieldset>` and `<legend>`).
- Messages say what is wrong and how to fix it, in sentence case, one line, no period: "Enter a rent greater than 0".
- Toolbar search boxes and inline filters stay bare controls with `aria-label`.

## Tests

- One integration test file per component: `tests/integration/components/<name>-test.js`. Parts tested inside their parent are listed in `scripts/check-coverage.mjs`.
- The test file names every documented arg, callback and named block, and renders the default block in block form. `node scripts/check-coverage.mjs` enforces this contract against `docs-app/generated/components.json`.
- Select elements by their `data-test-wu-*` hooks.

## Commands

```bash
pnpm build          # rollup build of the addon into dist/
pnpm test           # development build into dist-tests/, then testem
pnpm docs           # regenerate components.json, llms-full.txt and the README list
pnpm lint:publish   # build, then publint
pnpm start          # vite dev server for the docs app
```

## Component sources

Components are `.gjs` files. Never add a new `.hbs` or `.js` component.
