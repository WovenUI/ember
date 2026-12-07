# WovenUI Ember

Glimmer components for Ember that render the WovenUI components kit and own its state.

**[Docs and live examples](https://wovenui.com/ember/)** · [Components kit](https://wovenui.com/components/) · [WovenUI core](https://wovenui.com/)

## What it is

- **Components over the CSS kit.** Each component renders the markup of [`@wovenui/components`](https://wovenui.com/components/) (`wu-btn`, `wu-field`, `wu-modal`) and handles arguments, callbacks, focus and keyboard in Ember.
- **Tokens from core.** Colors, spacing, radii and type come from [`@wovenui/core`](https://wovenui.com/), configured once by your app. The kit owns no colors, so it follows your theme.
- **An SCSS layer.** `styles/index.scss` loads the components kit and adds the Ember-only parts (layers, tooltips, data table, page recipes).
- **No icons shipped.** `Woven::Icon` renders icon font classes (`ph ph-{name}`); load the icon font in your app (see Icons below).
- **Tooltips from the kit.** `Woven::TooltipHost` shows a tooltip for any element with `data-tooltip`, positioned and flipped in JavaScript. Turn off the CSS tooltips of core (below), so one tooltip shows, not two.

## Install

```bash
npm install -D @wovenui/ember sass-embedded @wovenui/core
```

`@wovenui/core` is a peer dependency: your app configures it. `ember-source` and `@glimmer/component` are peers too. `@wovenui/components`, which provides the `wu-*` classes the components render, is a dependency of the kit and installs with it.

The data table builds on `ember-table`, a classic addon, and an Ember 7 app needs two settings for it, or the build fails. Override `ember-cli-htmlbars`, because `ember-table` pulls a version that crashes on Ember 7:

```json
// package.json (pnpm: overrides in pnpm-workspace.yaml; yarn: resolutions)
"overrides": {
  "ember-cli-htmlbars": "^7.0.1"
}
```

Turn off test selector stripping in the `EmberApp` options of `ember-cli-build`, because stripping fails while compiling `ember-table`:

```js
'ember-test-selectors': { strip: false },
```

Give `optimizeDeps` its own object in `vite.config.mjs`. `@embroider/vite` adds its optimizer plugins to that object in place, so without one a dev server restart adds them twice and the `ember-table` templates render as code text:

```js
export default defineConfig({
  optimizeDeps: {},
  // ...
});
```

## Setup

### Styles

Configure core first, then load the kit once, in the global stylesheet. The kit's markup uses core utility classes, so they must be on:

```scss
// app/styles/app.scss
@use "@wovenui/core" as * with (
  $brand: #266591,
  $generate-utility-classes: true,
  $feature-flags: ("tooltips": false),
);

@use "@wovenui/ember/styles/index";
```

The kit loads `@wovenui/core/mixins`, so it reads the same configuration. Compile through Vite, which resolves the package `sass` exports: import the stylesheet once from `app/app.js` (`import './styles/app.scss';`).

### Hosts

Render the hosts once in `app/templates/application.gjs`, after the routed content and in this order. Each component is its own module under `@wovenui/ember/components/`:

```gjs
// app/templates/application.gjs
import ToastRegion from '@wovenui/ember/components/toast-region';
import LayerHost from '@wovenui/ember/components/layer-host';
import TooltipHost from '@wovenui/ember/components/tooltip-host';
import DialogHost from '@wovenui/ember/components/dialog-host';

<template>
  {{outlet}}

  <ToastRegion />
  <LayerHost />
  <TooltipHost />
  <DialogHost />
</template>
```

- `ToastRegion` renders the toasts of the `notifications` service.
- `LayerHost` is the body-level layer that dropdown menus, popovers and tooltips render into. Modals and drawers carry their own layer, because an open modal dialog makes the rest of the page inert.
- `TooltipHost` comes after `LayerHost`, so a tooltip on a menu item paints above the menu.
- `DialogHost` renders the confirm dialog of the `dialogs` service.

An app with `app/templates/application.hbs` writes the same hosts with no imports, as `<Woven::ToastRegion />`, `<Woven::LayerHost />`, `<Woven::TooltipHost />` and `<Woven::DialogHost />` after `{{outlet}}`.

### Icons

`Woven::Icon` and the `@icon` arguments render [Phosphor](https://phosphoricons.com/) icon font classes (`ph ph-{name}`), so an app that uses icons loads the Phosphor web font itself.

## First example

A component with its own state, so `this` is the component:

```gjs
// app/components/property-form.gjs
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import Button from '@wovenui/ember/components/button';
import Field from '@wovenui/ember/components/field';
import Input from '@wovenui/ember/components/input';

export default class PropertyForm extends Component {
  @service notifications;
  @tracked name = '';

  @action updateName(value) {
    this.name = value;
  }

  @action save() {
    this.notifications.success(`Saved ${this.name}`);
  }

  <template>
    <Field @label="Property name" @hint="Shown to tenants on the portal">
      <Input @value={{this.name}} @onInput={{this.updateName}} />
    </Field>

    <Button @variant="brand" @text="Save" @onClick={{this.save}} />
  </template>
}
```

`Woven::Field` links its label and message to the control inside it. `@onInput` receives the new value. In an `.hbs` route template `this` is the controller; a `.gjs` route template reads it as `@controller`.

## Components

<!-- components:start -->
- `Woven::Accordion`: Shows a stack of collapsible panels, one per item, built on native `details` and `summary`.
- `Woven::Alert`: Shows a message box with an optional title, description, action row and dismiss button.
- `Woven::Autocomplete`: Picks one record from a list filtered as the user types, local or searched remotely, with an optional create row.
- `Woven::AvatarGroup`: Overlaps several avatars into one stack, for assignees and participants.
- `Woven::Avatar`: Shows a person or entity as an image, initials or a glyph, with an optional presence dot.
- `Woven::Badge`: Shows a short label, a count or a status dot, inline or pinned to the corner of its block content.
- `Woven::Breadcrumb`: Shows the path to the current page as a trail of links.
- `Woven::BtnGroup`: Lays out a run of buttons, either joined into one bar or spaced in a row.
- `Woven::Button`: Triggers an action, submits a form, or links to a route.
- `Woven::Card`: Groups related content in a bordered surface with an optional header, body and footer.
- `Woven::Checkbox`: Toggles one boolean option with a native checkbox inside its label.
- `Woven::ConfirmModal`: Asks the user to confirm or cancel one action in a native modal `dialog`.
- `Woven::DataTable`: Shows rows of records in columns, with optional sorting, selection, pinning, reordering, resizing, tree rows and cell editing.
- `Woven::DescList`: Shows term and description pairs in a native description list.
- `Woven::DetailPage`: Lays out a record page: a page header with parent crumbs, title, meta and actions, then the body.
- `Woven::DialogHost`: Renders the confirm and alert dialogs opened through the `dialogs` service.
- `Woven::Divider`: Separates content with a horizontal or vertical rule, optionally with a centered label.
- `Woven::Dot`: Marks a status with a small colored dot.
- `Woven::Drawer`: Slides a modal panel in from an edge of the screen for filters, edit forms and previews.
- `Woven::Dropdown`: Picks one value from a list, or opens an action menu from a custom trigger.
- `Woven::EmptyState`: Fills an empty list, table or panel with an icon, a title, a short explanation and actions.
- `Woven::FieldGroup`: Groups related controls, usually checkboxes or radios, under one legend with one message.
- `Woven::FieldMessage`: Renders the message line shared by `Woven::Field` and `Woven::FieldGroup`.
- `Woven::Field`: Wraps one control with its label and message, and wires them together.
- `Woven::FormActions`: Lines up the buttons at the end of a form.
- `Woven::Icon`: Renders a Phosphor icon by name.
- `Woven::InfoRow`: Shows one label and value pair on a line, for summaries inside a card or panel.
- `Woven::InputGroup`: Joins a control with text addons before or after it, such as a currency or a URL scheme.
- `Woven::Input`: Single-line text input, with optional prefix, suffix and clear button.
- `Woven::LayerHost`: Mounts the body-level layer that hosts dropdown menus, popovers and tooltips.
- `Woven::ListItem`: One row with main content and trailing actions, for lists built from your own items.
- `Woven::ListPage`: Lays out a record list page: header, optional summary and switcher, toolbar, body and footer.
- `Woven::List`: Renders a list of short rows from strings, labeled items or your own list items.
- `Woven::Modal`: Shows a modal dialog with a header, a body and an optional footer.
- `Woven::PageHeader`: Heads a page with its title, a subtitle, a breadcrumb row, meta facts and actions.
- `Woven::Pagination`: Pages through a long list: a range status, previous and next, page numbers and an optional per-page select.
- `Woven::Panel`: Groups related content on a padded surface with an optional header and footer.
- `Woven::Popover`: Opens a small non-modal panel anchored to a trigger, with an optional title and action row.
- `Woven::ProgressCircle`: Shows a percentage as a ring, with an optional value at its center.
- `Woven::Progress`: Shows how far a task has run as a native progress bar.
- `Woven::Radio`: One native radio with its label; a set shares a name.
- `Woven::Segmented`: Picks one option, or several, from a short row of segments.
- `Woven::Select`: A native select built from a list of options.
- `Woven::SidebarLink`: A sidebar row that runs an action instead of navigating.
- `Woven::Sidebar`: The main navigation column, with a brand header, navigation content and a footer.
- `Woven::Skeleton`: A loading placeholder in the shape of the content to come.
- `Woven::Spinner`: An indeterminate loading indicator.
- `Woven::SplitButton`: One primary action joined to a caret that opens a menu of related actions.
- `Woven::Stat`: Shows one headline figure with its label and an optional change line.
- `Woven::TableSection`: Frames a table with a heading row: title and meta on the start side, actions and the table options on the end side.
- `Woven::Tabs`: Switches between views with a tab list and one panel, controlled or uncontrolled.
- `Woven::Tag`: Labels an item with a short category, optionally removable.
- `Woven::Text`: Renders body text with a size, tone, weight and line limit.
- `Woven::Textarea`: Multi-line text control with a validation status.
- `Woven::TimelineItem`: One event on a `Woven::Timeline`: title, time, body and a trailing meta line.
- `Woven::Timeline`: Lists events in order on a vertical rail.
- `Woven::Title`: Renders a heading whose level and visual size are chosen apart.
- `Woven::ToastRegion`: Renders the toasts queued by the `notifications` service; mount it once in the application template.
- `Woven::Toggle`: On and off switch built on a native checkbox with `role="switch"`.
- `Woven::Toolbar`: Lays out a row of controls with groups, separators and an end group.
- `Woven::TooltipHost`: Shows the one tooltip for every `data-tooltip` trigger on the page; mount it once in the application template.
- `Woven::Topbar`: The application header: navigation toggle, brand, search, actions and the signed-in user.

**Services**

- `dialogs`: Opens one confirm or alert dialog at a time from code and resolves with the answer.
- `layer`: Hosts anchored overlays (menus, popovers, tooltips) at body level, or inside the open dialog that holds their trigger.
- `notifications`: Queues toast messages that `Woven::ToastRegion` renders.
- `tooltip`: Holds the one tooltip `Woven::TooltipHost` renders, read from a trigger's `data-tooltip` attributes.
- `woven-storage`: Keeps kit UI state, such as data table layouts, in the browser's `localStorage` as JSON.

**Modifiers**

- `anchor`: Positions a body-level element against its trigger, viewport-fixed, flipping to the opposite side when there is no room.
- `dialog-transition`: Sequences the enter and leave of a dialog from an `open` flag, so the kit transition plays both ways.
- `dialog`: Drives a native `dialog` as a modal: open state, Escape, backdrop click, focus and scroll lock.
- `tooltip-fit`: Keeps the tooltip element inside the viewport and its arrow pointing at the trigger.

**Utilities**

- `dialog-focus`: Focus trap, focus restore and scroll lock shared by every modal dialog; `isTopmostDialog` tells app code whether its dialog is the one on top (for keyboard shortcuts inside a modal).
<!-- components:end -->

Every component is used as `Woven::{Name}` in `.hbs` templates, or imported from `@wovenui/ember/components/{name}` in `.gjs` files. Services: `dialogs`, `layer`, `notifications`, `tooltip`, `woven-storage`.

## AI guide

`llms-full.txt` ships in `dist`, with its index `llms.txt`, and is also at [wovenui.com/ember/llms-full.txt](https://wovenui.com/ember/llms-full.txt). Give it to an AI coding assistant so it writes correct Ember markup: every component, its arguments, callbacks and blocks.

## Documentation

- [Ember kit docs](https://wovenui.com/ember/), one page per component with live examples
- [WovenUI Components](https://wovenui.com/components/), the markup and classes the kit renders
- [WovenUI core](https://wovenui.com/), tokens, themes and configuration

## Contributing

Read [CONVENTIONS.md](CONVENTIONS.md) before changing a component or a style.

## License

WovenUI Ember is open source under the [MIT License](LICENSE). Copyright (c) AALA IT Solutions.
