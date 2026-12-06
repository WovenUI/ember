// Reads the doc block of every src/{components,services,modifiers,utils}/**/*.{js,gjs} into
// docs-app/generated/components.json, llms-full.txt and llms.txt (in dist/ and docs-app/public/) and the
// README component list.
// Grammar: CONVENTIONS.md. Usage: node scripts/build-docs.mjs [--allow-missing]
// Malformed blocks always fail. A source file without a block fails unless --allow-missing;
// the data table cell components (components/cell/) are documented under Woven::DataTable.
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import tryScenarios from '../.try.mjs';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const SRC = join(root, 'src');
const KINDS = { components: 'component', services: 'service', modifiers: 'modifier', utils: 'util' };
const HEADS = Object.values(KINDS);
const TAGS = ['renders', 'arg', 'callback', 'block', 'attribute', 'state', 'method', 'example', 'since'];
const SEMVER = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-[0-9A-Za-z.-]+)?$/;
const BANNED = /[\u2014\u2192]/;
const SIGNATURE = /^(\S+) (\((?:[^()]|\([^()]*\))*\)(?: => \S+)?) - (.+)$/;
const ITEM = {
  // The default ends at the first `] - `, so it may hold brackets: [[]], [[50, 100]].
  arg: /^(\S+) \{([^}]+)\}(?: \[(.+?)\])? - (.+)$/,
  callback: SIGNATURE,
  method: SIGNATURE,
  block: /^(\S+) - (.+)$/,
  attribute: /^(\S+) - (.+)$/,
  state: /^(\S+) - (.+)$/,
};

function sourceFiles() {
  const files = [];
  const walk = (dir) => {
    for (const entry of readdirSync(dir, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
      const path = join(dir, entry.name);
      if (entry.isDirectory()) walk(path);
      else if (/\.g?js$/.test(entry.name) && !entry.name.startsWith('-')) files.push(path);
    }
  };
  for (const dir of Object.keys(KINDS)) if (existsSync(join(SRC, dir))) walk(join(SRC, dir));
  return files;
}

// Returns { doc, errors }: doc is null when the file has no block with a head tag
export function parseFile(file, text) {
  const rel = relative(root, file);
  const kind = KINDS[relative(SRC, file).split('/')[0]];
  const errors = [];
  const blocks = [...text.matchAll(/\/\*\*([\s\S]*?)\*\//g)].map((m) => ({
    start: text.slice(0, m.index).split('\n').length,
    lines: m[1].split('\n').map((l) => l.replace(/^\s*\* ?/, '').replace(/\s+$/, '')),
  }));
  const headed = blocks.filter((b) => new RegExp(`^@(${HEADS.join('|')}) `).test(b.lines.find((l) => l !== '') ?? ''));
  if (!headed.length) return { doc: null, errors };
  if (headed.length > 1) errors.push(`${rel}: only one doc block per file`);

  const { start, lines } = headed[0];
  const err = (i, msg) => errors.push(`${rel}:${start + i}: ${msg}`);
  const doc = { kind, name: null, file: relative(SRC, file), renders: [], description: [], args: [], callbacks: [], blocks: [], attributes: [], states: [], methods: [], examples: [], since: null };
  let paragraph = [];
  let tagged = false;
  let example = null;

  lines.forEach((line, i) => {
    if (example && (line === '' || line.startsWith('  '))) return example.push(line.slice(2));
    example = null;
    if (line !== '' && BANNED.test(line)) err(i, 'no em dashes or arrows');
    if (doc.name === null) {
      if (line === '') return;
      const [, head, name] = line.match(/^@(\S+) (\S+)$/) ?? [];
      if (head !== kind) err(i, `head tag must be @${kind} <name> in this folder`);
      doc.name = name ?? line;
      return;
    }
    if (!line.startsWith('@')) {
      if (tagged && line !== '') err(i, 'text after a tag must be indented example code');
      else if (line === '' && paragraph.length) doc.description.push(paragraph.join(' ')), (paragraph = []);
      else if (line !== '') paragraph.push(line);
      return;
    }
    if (paragraph.length) doc.description.push(paragraph.join(' ')), (paragraph = []);
    tagged = true;
    const [, tag, rest = ''] = line.match(/^@(\S+)(?: (.*))?$/);
    if (!TAGS.includes(tag)) return err(i, `unknown tag @${tag}`);
    if (tag === 'since') {
      if (doc.since) err(i, '@since appears twice');
      if (SEMVER.test(rest)) doc.since = rest;
      else err(i, `@since "${rest}" is not a version`);
    } else if (tag === 'renders') {
      const names = rest.split(', ');
      if (!names.every((n) => /^wu-[a-z0-9-]+$/.test(n))) err(i, '@renders takes a comma list of wu- classes');
      doc.renders.push(...names);
    } else if (tag === 'example') {
      if (!['hbs', 'js'].includes(rest)) err(i, 'write @example hbs or @example js');
      example = [];
      doc.examples.push({ lang: rest, code: example });
    } else {
      const m = rest.match(ITEM[tag]);
      if (!m) return err(i, `@${tag} does not match its format (CONVENTIONS.md)`);
      const list = doc[`${tag}s`];
      if (list.some((x) => x.name === m[1])) err(i, `@${tag} ${m[1]} appears twice`);
      if (tag === 'arg') list.push({ name: m[1], type: m[2], default: m[3] ?? null, description: m[4] });
      else if (m.length === 4) list.push({ name: m[1], signature: m[2], description: m[3] });
      else list.push({ name: m[1], description: m[2] });
    }
  });
  if (paragraph.length) doc.description.push(paragraph.join(' '));

  for (const ex of doc.examples) {
    while (ex.code.at(-1) === '') ex.code.pop();
    if (!ex.code.length) errors.push(`${rel}: @example has no code`);
    ex.code = ex.code.join('\n');
  }
  if (!doc.description.length) errors.push(`${rel}: block has no description`);
  if (!doc.since) errors.push(`${rel}: block has no @since`);
  return { doc, errors };
}

// Every @renders class must be part of the @wovenui/components contract
function checkRenders(docs) {
  const kit = join(root, 'node_modules/@wovenui/components/dist/llms-full.txt');
  if (!existsSync(kit)) return [];
  const text = readFileSync(kit, 'utf8');
  return docs.flatMap((d) =>
    d.renders.filter((c) => !new RegExp(`(^|[^a-z-])${c}([^a-z-]|$)`, 'm').test(text)).map((c) => `src/${d.file}: @renders ${c} is not in @wovenui/components`)
  );
}

const table = (head, rows) =>
  [`| ${head.join(' | ')} |`, `| ${head.map(() => '---').join(' | ')} |`, ...rows.map((r) => `| ${r.join(' | ')} |`)].join('\n');
const code = (names) => names.map((n) => `\`${n}\``).join(', ');
const cell = (text) => text.replace(/\|/g, '\\|');
const summary = (d) => d.description[0].split(/(?<=\.) (?=[A-Z`@])/)[0];
const GROUPS = [['component', null], ['service', 'Services'], ['modifier', 'Modifiers'], ['util', 'Utilities']];
// One list per kind, components first, so a services or modifiers entry never reads as a component
const index = (docs) =>
  GROUPS.map(([kind, title]) => [title, docs.filter((d) => d.kind === kind)])
    .filter(([, items]) => items.length)
    .map(([title, items]) => [title && `**${title}**`, items.map((d) => `- \`${d.name}\`: ${summary(d)}`).join('\n')].filter(Boolean).join('\n\n'))
    .join('\n\n');

function section(d) {
  const facts = [
    `- Kind: ${d.kind}`,
    d.renders.length ? `- Kit classes: ${code(d.renders)}` : null,
    `- Source: \`src/${d.file}\``,
    `- Since: ${d.since}`,
  ].filter(Boolean);
  const out = [`## ${d.name}`, ...d.description, facts.join('\n')];
  if (d.examples.length) out.push('### Usage', ...d.examples.map((ex) => `\`\`\`${ex.lang}\n${ex.code}\n\`\`\``));
  if (d.args.length)
    out.push('### Arguments', table(['Argument', 'Type', 'Default', 'Description'], d.args.map((a) => [`\`${a.name}\``, cell(a.type), a.default ? `\`${a.default}\`` : '', a.description])));
  for (const [title, label, items] of [['Callbacks', 'Callback', d.callbacks], ['Methods', 'Method', d.methods]])
    if (items.length) out.push(`### ${title}`, table([label, 'Signature', 'Description'], items.map((c) => [`\`${c.name}\``, `\`${c.signature}\``, c.description])));
  for (const [title, label, items] of [['Blocks', 'Block', d.blocks], ['Attributes', 'Attributes', d.attributes], ['States', 'State', d.states]])
    if (items.length) out.push(`### ${title}`, table([label, 'Description'], items.map((b) => [`\`${b.name}\``, b.description])));
  return out.join('\n\n');
}

const readPkg = () => JSON.parse(readFileSync(join(root, 'package.json'), 'utf8'));
// Values the guide states about versions are read here, never written into prose by hand.
const facts = (pkg) => ({
  ember: pkg.peerDependencies['ember-source'],
  emberTested: tryScenarios.scenarios.map((s) => s.name.match(/^ember-(?:lts-)?(\d+\.\d+)$/)?.[1]).filter(Boolean),
  glimmer: pkg.peerDependencies['@glimmer/component'],
  core: pkg.peerDependencies['@wovenui/core'],
  table: pkg.dependencies['ember-table'],
  tablePrerelease: /-/.test(pkg.dependencies['ember-table']),
  preOne: /^0\./.test(pkg.version),
});

function llms(docs) {
  const pkg = readPkg();
  const f = facts(pkg);
  return [
    '# WovenUI Ember LLM Guide',
    `**Package**: \`${pkg.name}\`. Glimmer components for Ember that render \`@wovenui/components\` markup on \`@wovenui/core\` tokens.`,
    '**Purpose**: Drop this file into a project so an AI assistant writes correct WovenUI Ember templates.',
    "**Source of truth**: the package `src/`. Every component section below is generated from the doc block in its source file; when this guide and the source disagree, the source wins.",
    'Companion references: the markup contract of the CSS kit, https://wovenui.com/components/llms-full.txt, and the core reference, https://wovenui.com/llms-full.txt.',
    '## What WovenUI Ember Is',
    [
      `\`${pkg.name}\` is a set of Glimmer components for Ember. Each component renders the markup of \`@wovenui/components\`, the WovenUI CSS kit, and that markup is styled from the design tokens of \`@wovenui/core\`. The chain has three layers: the Ember component owns arguments, state, focus and keyboard; the kit owns the look; core owns every color, space, radius and font size.`,
    ].join('\n'),
    '### What it gives',
    [
      '- **Native elements first.** `Woven::Modal`, `Woven::Drawer` and `Woven::ConfirmModal` are a native `dialog` opened with `showModal()`. `Woven::Accordion` is `details` and `summary`. `Woven::Checkbox`, `Woven::Radio`, `Woven::Toggle` and `Woven::Segmented` are native inputs, `Woven::Select` a native `select`, `Woven::Progress` a native `progress`. `Woven::Button` renders a `button`, an `a` or a `LinkTo`.',
      '- **Accessibility wired in.** `Woven::Field` links the label to its control and writes `aria-invalid`, `aria-describedby` and `aria-required` onto it; `Woven::FieldGroup` does the same for every control in its `fieldset`. Modal dialogs trap focus, return it to the trigger on close and lock page scroll. Toasts render in a polite live region (`role="log"`). Avatars, spinners and icons carry accessible names.',
      '- **Keyboard.** `Woven::Tabs` and `Woven::Segmented` move with arrow keys, Home and End over enabled items. `Woven::Dropdown` moves the highlight with arrow keys, picks with Enter, and closes with Escape or Tab. `Woven::Popover` follows the focus order of a native popover. Escape closes an open menu or tooltip before the dialog around it.',
      '- **Right to left.** Arrow keys in Tabs and Segmented follow the reading direction. `Woven::Icon` mirrors icons whose name has a `left` or `right` segment under `dir="rtl"`. Anchored overlays take the direction of their trigger. Badge counts such as `99+` are isolated so they never read `+99`. `Woven::DataTable` mirrors column order and pinned sides.',
      '- **Theming through core tokens.** The Ember styles hold no color values; components read the `--wu-*` tokens of core through the kit, so light and dark themes, `data-theme` sections and the app\'s core configuration apply unchanged.',
      '- **Both template styles.** Every component works in strict mode `.gjs` files (imported) and in classic `.hbs` templates (`Woven::Name`, no import).',
      '- **Services behind four hosts.** `Woven::ToastRegion`, `Woven::LayerHost`, `Woven::TooltipHost` and `Woven::DialogHost`, mounted once, back the services `notifications` (toasts), `dialogs` (confirm and alert from code, resolving with the answer), `layer` (overlays at body level, or inside the open dialog that holds their trigger), `tooltip` (one tooltip for every `data-tooltip` element) and `wovenStorage` (UI state such as table layouts in `localStorage`).',
      '- **Page recipes.** `Woven::ListPage`, `Woven::DetailPage` and `Woven::TableSection` compose header, toolbar, table and body regions into record list and record detail pages.',
      '- **Test hooks.** Components render `data-test-wu-*` attributes for tests.',
    ].join('\n'),
    '### Requirements',
    [
      `- \`ember-source\` \`${f.ember}\`, \`@glimmer/component\` \`${f.glimmer}\` and \`@wovenui/core\` \`${f.core}\` are peer dependencies; the app configures core.`,
      `- The full test suite runs on Ember ${f.emberTested.slice(0, -1).join(', ')} and ${f.emberTested.at(-1)} (the \`.try.mjs\` scenarios in CI).`,
      `- \`Woven::DataTable\` builds on \`ember-table\`, pinned at \`${f.table}\`. It is a dependency of the kit and installs with it; the kit styles put the kit table look on its markup. \`ember-table\` is a classic addon, so the app adds the build settings listed under Install.`,
    ].join('\n'),
    '## Choosing a component',
    table(
      ['Need', 'Use'],
      [
        ['A value from a short fixed list, native behavior', '`Woven::Select` (a native `select`; `@onChange` receives a string)'],
        ['A value from a long list, with search, groups or remote options', '`Woven::Dropdown` (`@filterable`, `@remote` with `@onSearch`)'],
        ['One record picked by typing, local or remote, with an optional create row', '`Woven::Autocomplete`'],
        ['An action menu from your own trigger', '`Woven::Dropdown` with a `trigger` block; beside one main action, `Woven::SplitButton`'],
        ['A few options shown at once as one joined control', '`Woven::Segmented` (`@multiple` for several)'],
        ['An on and off switch, or a checked option', '`Woven::Toggle` (native checkbox with `role="switch"`), `Woven::Checkbox`'],
        ['A label, a control and its message', '`Woven::Field` around the control; `Woven::FieldGroup` for a set of checkboxes or radios'],
        ['Yes or no before an action', '`this.dialogs.confirm({ title, message })` with `Woven::DialogHost` mounted; `Woven::ConfirmModal` when the template owns the open state'],
        ['A form or content over the page', '`Woven::Modal`; a panel from an edge (filters, edit forms, previews) is `Woven::Drawer`'],
        ['A small non-modal panel next to a trigger', '`Woven::Popover`'],
        ['A text hint on hover and focus', '`data-tooltip="..."` on any element, with `Woven::TooltipHost` mounted'],
        ['A message that comes and goes', '`this.notifications.success(message)` with `Woven::ToastRegion` mounted; a message that stays in the page is `Woven::Alert`'],
        ['Rows of records with sorting, selection, pinning or editing', '`Woven::DataTable`; a short list of rows is `Woven::List` or `Woven::ListItem`'],
        ['A record list page or a record page', '`Woven::ListPage`, `Woven::DetailPage`'],
        ['A kit part with no component (a checkable chip, toolbar groups, a card link)', 'Kit markup with the `wu-*` classes of the components guide'],
      ]
    ),
    '## Install',
    [
      '- `pnpm add @wovenui/ember @wovenui/components @wovenui/core sass-embedded`. `@wovenui/core` is a peer dependency the app configures; `ember-source` and `@glimmer/component` are peers too.',
      '- In the global stylesheet, configure core first with its utility classes on and its CSS tooltips off, then load the kit once: `@use "@wovenui/core" as * with ($generate-utility-classes: true, $feature-flags: ("tooltips": false));` followed by `@use "@wovenui/ember/styles/index";`. The kit markup uses core utility classes, so they must be on; with the CSS tooltips off, one tooltip shows, not two. Compile through Vite, which resolves the package `sass` exports.',
      "- Mount the hosts once in `app/templates/application.gjs`, after `{{outlet}}` and in this order: `<ToastRegion />`, `<LayerHost />`, `<TooltipHost />`, `<DialogHost />`, each imported from its own module (`import ToastRegion from '@wovenui/ember/components/toast-region';`). An app with `app/templates/application.hbs` writes them with no imports: `<Woven::ToastRegion />`, `<Woven::LayerHost />`, `<Woven::TooltipHost />`, `<Woven::DialogHost />`.",
      '- The data table builds on `ember-table`, a classic addon. An Ember 7 app sets `overrides: ember-cli-htmlbars: ^7.0.1` in `pnpm-workspace.yaml` and `\'ember-test-selectors\': { strip: false }` in the `EmberApp` options of `ember-cli-build`, or the build fails.',
      '- Give `optimizeDeps` its own object in `vite.config.mjs` (`optimizeDeps: {}`). `@embroider/vite` adds its optimizer plugins to that object in place, so without one a dev server restart adds them twice and the `ember-table` templates render as code text.',
      '- Icons: `Woven::Icon` and every `@icon` that is a lowercase kebab name render Phosphor icon font classes (`ph ph-{name}`). The kit ships no icons; the app loads the Phosphor icon font.',
    ].join('\n'),
    '## Rules',
    [
      '- In `.hbs` templates components are invoked as `Woven::Name` (`<Woven::Button />`), with no import. In `.gjs` files each is imported from `@wovenui/ember/components/{name}` (`import Button from \'@wovenui/ember/components/button\';`) and invoked by that name (`<Button />`). Services are injected by their camel case name (`@service notifications;`, `@service wovenStorage;` for `woven-storage`). Modifiers are used in element position (`{{anchor this.trigger placement="bottom"}}`); an argument described as positional comes first, unnamed.',
      '- Arguments are only those listed for each component. Unknown values for a variant or size argument render the default look.',
      '- Callbacks are arguments named `@onX`, passed a function (`@onClick={{this.save}}`). `Woven::Input`, `Woven::Textarea`, `Woven::Select`, `Woven::Checkbox`, `Woven::Radio` and `Woven::Toggle` are controlled: pass `@value` or `@checked` and update it in `@onInput` or `@onChange`, which receive the new value first and the event second.',
      '- Named blocks use the `<:name>` syntax. When a component is given a named block, its default content must also be written as `<:default>`.',
      '- Kit classes come from `@wovenui/components`. Pass extra classes and attributes as plain HTML attributes; each component lists under Attributes where they land (usually the root element, the native control for `Woven::Input`, `Woven::Select` and `Woven::Textarea`).',
      '- Color and emphasis words use core role names (`brand`, `success`, `danger`, `warning`, `info`). Never `primary`.',
      '- Validation: set `@status` (`error`, `warning` or `success`) on `Woven::Field` or `Woven::FieldGroup` and put the message in `@hint`; `@invalid` and `@valid` are aliases for error and success. A field given `@hint`, even while it is undefined, reserves its message line (kit `reserve-space`), so a message appears without moving the layout.',
      '- Forms: wrap the fields in `<form class="wu-form">` (an Ember kit class from `styles/form.scss`): fields sit one space step apart and other children get section spacing. Add `reserve-space` (`class="wu-form reserve-space"`) to reserve a message line under every field.',
      '- Modal, Drawer and ConfirmModal are controlled: the caller passes `@open` and sets it to false in `@onClose`, which the close button, the backdrop and Escape call. Alert and Tag call `@onClose` and never hide themselves.',
      '- Tooltips are attributes, not a component: `data-tooltip` (the text), `data-tooltip-position` (`top`, `bottom`, `start`, `end`, `top-start`, `top-end`, `bottom-start`, `bottom-end`; anything else renders top) and `data-tooltip-theme` (`light` or `dark`). `Woven::TooltipHost` shows one tooltip at a time for the whole page.',
      '- Anchored overlays (menus, popovers, tooltips) render on the nearest `wu-layer`: the body-level one from `Woven::LayerHost`, or the open dialog\'s own layer when the trigger sits in a dialog, so no ancestor clips them and they stay usable inside a modal.',
    ].join('\n'),
    '## Limitations',
    [
      `- \`Woven::DataTable\` depends on \`ember-table\` \`${f.table}\`${f.tablePrerelease ? ' (a prerelease)' : ''}, a classic addon. An Ember 7 app needs two build settings for it (the \`ember-cli-htmlbars\` override and \`'ember-test-selectors': { strip: false }\`), and a Vite app gives \`optimizeDeps\` its own object; see Install.`,
      '- The kit ships no icons. `Woven::Icon` and `@icon` arguments render Phosphor icon font classes, and the app loads the Phosphor font itself.',
      '- Styles ship as SCSS only, with no prebuilt CSS. The app compiles them with Sass after configuring `@wovenui/core`; Vite resolves the package `sass` exports.',
      '- Core\'s CSS tooltips must be off (`$feature-flags: ("tooltips": false)`), or two tooltips show.',
      '- The `dialogs` service shows one dialog at a time: a call while one is open rejects instead of queuing.',
      '- `wovenStorage` keys are shared by everyone using the browser until the app sets `keyPrefix` per user.',
      '- Kit gaps the components report rather than hide: `Woven::Button` variants `success`, `warning` and `info` render the default look; `Woven::Textarea` and `Woven::InputGroup` have no sizes; a warning field message takes the kit `info` tone.',
      f.preOne ? `- The package is below 1.0 (\`${pkg.version}\`).` : null,
    ].filter(Boolean).join('\n'),
    '## Anti-patterns',
    [
      '1. **Invoking `Woven::Name` in a `.gjs` file.** Strict mode templates resolve nothing by name: import the component from `@wovenui/ember/components/{name}`.',
      '2. **Hand-written kit markup where a component exists** (`wu-modal`, `wu-tabs`, `wu-field`). The component carries the focus, keyboard and ARIA wiring; plain markup is for kit parts with no component.',
      '3. **A host mounted in a route template, or twice.** Each host is mounted once, in the application template, after `{{outlet}}`.',
      '4. **Expecting a component to close itself.** Modal, Drawer, ConfirmModal, Alert and Tag report through `@onClose`; the caller changes the state.',
      '5. **`@value` without updating it.** Input, Textarea, Select, Checkbox, Radio and Toggle are controlled: update the value in `@onInput` or `@onChange`.',
      '6. **Reading `event.target` in a callback.** `@onInput` and `@onChange` receive the new value first and the event second.',
      '7. **A number `@value` on `Woven::Select`.** An option is selected when its value strictly equals `@value`, and `@onChange` returns the native string: keep the value a string, or convert it in the callback.',
      '8. **Physical tooltip sides.** `data-tooltip-position="left"` renders top; positions are logical (`start`, `end`).',
      '9. **Hard-coded colors or `primary`.** Use role names and core tokens, so themes and `data-theme` sections apply.',
      '10. **Data table rows without a unique `id`.** Selection, editing and the row test hook match rows by `id`.',
    ].join('\n'),
    '## Anti-hallucination table',
    table(
      ['Wrong', 'Correct', 'Notes'],
      [
        ['`<Woven::Field @error="Required">`', '`<Woven::Field @hint="Required" @status="error">`', 'There is no `@error`; `@hint` carries the error while the status is error'],
        ['`@live`, `class="wu-field live"`', '`@hint` on the Field, or `<form class="wu-form reserve-space">`', 'The kit `live` modifier no longer exists; `reserve-space` replaced it'],
        ['`data-tooltip-light`, `data-tooltip-dark`', '`data-tooltip-theme="light"`, `data-tooltip-theme="dark"`', 'Any other value keeps the default theme'],
        ['`data-tooltip-position="left"`', '`data-tooltip-position="start"`', 'Logical sides; unknown values render top'],
        ['`<Woven::Tooltip>`', '`data-tooltip="..."` on the trigger', 'One `Woven::TooltipHost` serves the page'],
        ['`<Woven::Toast>`, `notifications.show()`', '`this.notifications.success(message)`', 'Also `info`, `warning`, `error` and `add(message, type, duration)`; `error` toasts stay until dismissed'],
        ['`window.confirm()`, `<Woven::Confirm>`', '`await this.dialogs.confirm({ title, message })`', 'Resolves true or false; `Woven::DialogHost` renders it'],
        ["`import Button from '@wovenui/ember/components/woven/button'`", "`import Button from '@wovenui/ember/components/button'`", '`Woven::` is the classic template name only'],
        ['`<Button />` in an `.hbs` template', '`<Woven::Button />`', 'Classic templates resolve `Woven::` names with no import'],
        ['`@variant="primary"`', '`@variant="brand"`', 'Unknown variants render the default look'],
        ['`<Woven::Modal @isOpen={{...}}>`', '`<Woven::Modal @open={{this.open}} @onClose={{this.close}}>`', 'The caller sets `@open` to false'],
        ['`<Woven::Icon @name="trash" />`', '`<Woven::Icon @icon="trash" />`', 'Phosphor icon names'],
        ['`<Woven::Button @label="Save" />`', '`<Woven::Button @text="Save" />`', '`@label` belongs to `Woven::SplitButton`'],
        ['`<Woven::Tabs @selected={{...}}>`', '`<Woven::Tabs @activeTab={{...}} @onChange={{...}}>`', '`@onChange` receives `(tabId, tab)`'],
        ['`<Woven::Segmented @auto={{true}}>` for label-wide segments', '`<Woven::Segmented @fit={{true}}>`', '`@fill` is the full-width control'],
        ['`<Woven::Checkbox @onChange={{this.set}}>` reading `event.target.checked`', '`@onChange` receives `(checked, event)`', 'Input and Select receive `(value, event)`'],
        ['`<Woven::Table>`', '`<Woven::DataTable>`', 'Built on `ember-table`'],
      ].map((r) => r.map(cell))
    ),
    '## Components',
    index(docs),
    ...docs.map(section),
  ].join('\n\n') + '\n';
}

// llms.txt (https://llmstxt.org): the docs pages in sidebar order, each described by its page subtitle.
async function llmsIndex() {
  const pkg = readPkg();
  const f = facts(pkg);
  const { NAV_SECTIONS } = await import(join(root, 'docs-app/nav.js'));
  const site = 'https://wovenui.com/ember/';
  const page = (route) => {
    const name = route.replace(/^woven\./, '');
    const file = join(root, 'docs-app/pages', `${name}.gjs`);
    const subtitle = existsSync(file) ? readFileSync(file, 'utf8').match(/@subtitle="([^"]*)"/)?.[1] : null;
    if (!subtitle) throw new Error(`llms.txt: no @subtitle in docs-app/pages/${name}.gjs`);
    return { url: name === 'index' ? `${site}docs/` : `${site}docs/${name}`, subtitle };
  };
  const sections = NAV_SECTIONS.map(
    ({ label, items }) =>
      `## ${label}\n\n${items
        .map(({ route, label: title }) => {
          const { url, subtitle } = page(route);
          return `- [${title}](${url}): ${subtitle}`;
        })
        .join('\n')}`
  );
  const intro = `# WovenUI Ember

> \`${pkg.name}\` is a set of Glimmer components for Ember that render the markup of the WovenUI CSS kit (\`@wovenui/components\`), styled from the design tokens of WovenUI core (\`@wovenui/core\`). Native \`dialog\`, \`details\`, \`select\` and input elements, focus, keyboard and ARIA wiring, right to left support, theming through core tokens, and both \`.gjs\` and classic \`.hbs\` templates. Peer range: \`ember-source\` \`${f.ember}\`.

Install the package with \`@wovenui/components\` and \`@wovenui/core\`, configure core, load the kit styles and mount the four hosts. See [Overview](${site}docs/).

The WovenUI Ember guide for AI assistants (what the kit is, how to choose a component, install, rules, limitations, anti-patterns, and the arguments, callbacks and blocks of every component) is in [ember/llms-full.txt](${site}llms-full.txt).
The WovenUI Components guide (markup, modifiers, parts and states of every kit component) is in [components/llms-full.txt](https://wovenui.com/components/llms-full.txt).
The WovenUI core guide (syntax rules, every mixin, tokens, configuration) is in [llms-full.txt](https://wovenui.com/llms-full.txt), and the core index is in [llms.txt](https://wovenui.com/llms.txt).
`;
  return `${intro}\n${sections.join('\n\n')}\n`;
}

function updateReadme(docs) {
  const file = join(root, 'README.md');
  if (!existsSync(file)) return;
  const text = readFileSync(file, 'utf8');
  const start = '<!-- components:start -->';
  const end = '<!-- components:end -->';
  const a = text.indexOf(start);
  const b = text.indexOf(end);
  if (a < 0 || b < a) return;
  writeFileSync(file, `${text.slice(0, a + start.length)}\n${index(docs)}\n${text.slice(b)}`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const allowMissing = process.argv.includes('--allow-missing');
  const docs = [];
  const problems = [];
  const missing = [];
  for (const file of sourceFiles()) {
    const text = readFileSync(file, 'utf8');
    const { doc, errors } = parseFile(file, text);
    problems.push(...errors);
    const rel = relative(SRC, file);
    // A .gjs with no class is template only, like a lone .hbs before it: a block is optional.
    const templateOnly = rel.endsWith('.gjs') && !/^export default class /m.test(text);
    if (doc) docs.push(doc);
    else if (!templateOnly && !/^components\/cell\//.test(rel)) missing.push(`src/${rel}: no doc block with @${KINDS[rel.split('/')[0]]}`);
  }
  problems.push(...checkRenders(docs));
  if (missing.length && !allowMissing) problems.push(...missing);
  if (problems.length) {
    console.error(problems.join('\n'));
    process.exit(1);
  }
  mkdirSync(join(root, 'docs-app/generated'), { recursive: true });
  mkdirSync(join(root, 'dist'), { recursive: true });
  writeFileSync(join(root, 'docs-app/generated/components.json'), JSON.stringify({ components: docs }, null, 2) + '\n');
  const { emberTested } = facts(readPkg());
  writeFileSync(
    join(root, 'docs-app/generated/support.json'),
    JSON.stringify({ emberTested: `${emberTested.slice(0, -1).join(', ')} and ${emberTested.at(-1)}` }, null, 2) + '\n',
  );
  mkdirSync(join(root, 'docs-app/public'), { recursive: true });
  const guide = llms(docs);
  writeFileSync(join(root, 'dist/llms-full.txt'), guide);
  writeFileSync(join(root, 'docs-app/public/llms-full.txt'), guide);
  const llmsTxt = await llmsIndex();
  writeFileSync(join(root, 'dist/llms.txt'), llmsTxt);
  writeFileSync(join(root, 'docs-app/public/llms.txt'), llmsTxt);
  updateReadme(docs);
  console.log(`build-docs: ${docs.length} documented${missing.length ? `, ${missing.length} files without a block` : ''}`);
}
