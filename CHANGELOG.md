# Changelog

## [1.0.1] - 2026-12-08

Requires `@wovenui/components` 1.4.4 and `@wovenui/core` 2.6.1.

### Added

- `Woven::Modal` and `Woven::Drawer` `@bodyLabel`: names a scrolling body with no focusable control; the body gets `role="region"`, `tabindex="0"` and this `aria-label` (WCAG 2.1.1).
- `notifications` service `pause()` and `unpause()`: hold and resume every auto-dismiss timer, keeping the time each toast has left.

### Fixed

- `Woven::ToastRegion`: auto-dismiss pauses while the pointer is over the region or focus is inside it, and resumes on leave (WCAG 2.2.1). Dismissing a toast from the keyboard resumes the timers.
- Avatar away status and the unsorted table sort arrow reach 3:1, from `@wovenui/components` 1.4.4.

### Documentation

- `Woven::Text` `@subtle` uses `text-subtle`, below 4.5:1: for non-essential text only (icons, separators, meta).

## [1.0.0] - 2026-12-06

First public release: Glimmer components for Ember that render the WovenUI components CSS kit on WovenUI core, with services for dialogs, layers, toasts and tooltips, an SCSS layer for the parts the CSS kit leaves to an app, and a generated guide for AI agents in `llms-full.txt`.

Requires `@wovenui/components` 1.4.3 and `@wovenui/core` 2.6.1.

### Components

- `Woven::Accordion`: Shows a stack of collapsible panels, one per item, built on native `details` and `summary`.
- `Woven::Alert`: Shows a message box with an optional title, description, action row and dismiss button.
- `Woven::Autocomplete`: Picks one record from a list filtered as the user types, local or searched remotely, with an optional create row.
- `Woven::Avatar`: Shows a person or entity as an image, initials or a glyph, with an optional presence dot.
- `Woven::AvatarGroup`: Overlaps several avatars into one stack, for assignees and participants.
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
- `Woven::Field`: Wraps one control with its label and message, and wires them together.
- `Woven::Field` `@hint`: the one message line, toned by `@status` (error marks the control invalid); passing it, even undefined, reserves the line (kit `reserve-space`).
- `Woven::FieldGroup`: Groups related controls, usually checkboxes or radios, under one legend with one message.
- `Woven::FieldMessage`: Renders the message line shared by `Woven::Field` and `Woven::FieldGroup`.
- `Woven::FormActions`: Lines up the buttons at the end of a form.
- `Woven::Icon`: Renders a Phosphor icon by name.
- `Woven::InfoRow`: Shows one label and value pair on a line, for summaries inside a card or panel.
- `Woven::Input`: Single-line text input, with optional prefix, suffix and clear button.
- `Woven::InputGroup`: Joins a control with text addons before or after it, such as a currency or a URL scheme.
- `Woven::LayerHost`: Mounts the body-level layer that hosts dropdown menus, popovers and tooltips.
- `Woven::List`: Renders a list of short rows from strings, labeled items or your own list items.
- `Woven::ListItem`: One row with main content and trailing actions, for lists built from your own items.
- `Woven::ListPage`: Lays out a record list page: header, optional summary and switcher, toolbar, body and footer.
- `Woven::Modal`: Shows a modal dialog with a header, a body and an optional footer.
- `Woven::PageHeader`: Heads a page with its title, a subtitle, a breadcrumb row, meta facts and actions.
- `Woven::Pagination`: Pages through a long list: a range status, previous and next, page numbers and an optional per-page select.
- `Woven::Panel`: Groups related content on a padded surface with an optional header and footer.
- `Woven::Popover`: Opens a small non-modal panel anchored to a trigger, with an optional title and action row.
- `Woven::Progress`: Shows how far a task has run as a native progress bar.
- `Woven::ProgressCircle`: Shows a percentage as a ring, with an optional value at its center.
- `Woven::Radio`: One native radio with its label; a set shares a name.
- `Woven::Segmented`: Picks one option, or several, from a short row of segments.
- `Woven::Segmented` `@fit`: sizes each segment to its label (kit `fit`); segments share equal widths by default.
- `Woven::Select`: A native select built from a list of options.
- `Woven::Sidebar`: The main navigation column, with a brand header, navigation content and a footer.
- `Woven::SidebarLink`: A sidebar row that runs an action instead of navigating.
- `Woven::Skeleton`: A loading placeholder in the shape of the content to come.
- `Woven::Spinner`: An indeterminate loading indicator.
- `Woven::SplitButton`: One primary action joined to a caret that opens a menu of related actions.
- `Woven::Stat`: Shows one headline figure with its label and an optional change line.
- `Woven::TableSection`: Frames a table with a heading row: title and meta on the start side, actions and the table options on the end side.
- `Woven::Tabs`: Switches between views with a tab list and one panel, controlled or uncontrolled.
- `Woven::Tag`: Labels an item with a short category, optionally removable.
- `Woven::Text`: Renders body text with a size, tone, weight and line limit.
- `Woven::Textarea`: Multi-line text control with a validation status.
- `Woven::Timeline`: Lists events in order on a vertical rail.
- `Woven::TimelineItem`: One event on a `Woven::Timeline`: title, time, body and a trailing meta line.
- `Woven::Title`: Renders a heading whose level and visual size are chosen apart.
- `Woven::ToastRegion`: Renders the toasts queued by the `notifications` service; mount it once in the application template.
- `Woven::Toggle`: On and off switch built on a native checkbox with `role="switch"`.
- `Woven::Toolbar`: Lays out a row of controls with groups, separators and an end group.
- `Woven::TooltipHost`: Shows the one tooltip for every `data-tooltip` trigger on the page; mount it once in the application template.
- `Woven::Topbar`: The application header: navigation toggle, brand, search, actions and the signed-in user.

### Services

- `dialogs`: Opens one confirm or alert dialog at a time from code and resolves with the answer.
- `layer`: Hosts anchored overlays (menus, popovers, tooltips) at body level, or inside the open dialog that holds their trigger.
- `notifications`: Queues toast messages that `Woven::ToastRegion` renders.
- `tooltip`: Holds the one tooltip `Woven::TooltipHost` renders, read from a trigger's `data-tooltip` attributes.
- `woven-storage`: Keeps kit UI state, such as data table layouts, in the browser's `localStorage` as JSON.

### Modifiers

- `anchor`: Positions a body-level element against its trigger, viewport-fixed, flipping to the opposite side when there is no room.
- `dialog`: Drives a native `dialog` as a modal: open state, Escape, backdrop click, focus and scroll lock.
- `dialog-transition`: Sequences the enter and leave of a dialog from an `open` flag, so the kit transition plays both ways.
- `tooltip-fit`: Keeps the tooltip element inside the viewport and its arrow pointing at the trigger.

### Utilities

- `dialog-focus`: Focus trap, focus restore and scroll lock shared by every modal dialog; `isTopmostDialog` tells app code whether its dialog is the one on top (for keyboard shortcuts inside a modal).

### Styles

- `wu-form reserve-space`: Every field in the form reserves its message line, like the kit `wu-field reserve-space`; off by default.
