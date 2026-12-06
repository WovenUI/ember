import { array } from '@ember/helper';
import { htmlSafe } from '@ember/template';
import { pageTitle } from 'ember-page-title';
import Dropdown from '@wovenui/ember/components/dropdown';
import Text from '@wovenui/ember/components/text';
import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import stylesListing from '../examples/index/styles.scss?highlight';
import hostsListing from '../examples/index/application.gjs?highlight';

const STYLES_LISTING = htmlSafe(stylesListing);
const HOSTS_LISTING = htmlSafe(hostsListing);

const HOSTS = [
  { name: 'Woven::ToastRegion', signature: '@position', description: 'Renders notifications.toasts as role="log" aria-live="polite". Position: top-start, top-end, bottom-start, bottom-end. Sits at the toast z-index, above everything.' },
  { name: 'Woven::LayerHost', signature: '', description: 'A zero-size fixed div (.wu-layer) at the modal z-index that registers itself with the layer service. Dropdown menus and popovers render into it.' },
  { name: 'Woven::TooltipHost', signature: '', description: 'Installs delegated document listeners and renders one .wu-tooltip only while a tooltip is visible, into the layer nearest its trigger.' },
  { name: 'Woven::DialogHost', signature: '', description: 'Renders Woven::ConfirmModal from the dialogs service\'s current dialog.' },
];


const ANCHOR_WRITES = [
  { name: 'dir', description: 'Copied from the trigger.' },
  { name: 'position, inset, margin, transform', description: 'fixed, auto, 0, none; then left and top in px after clamping to the viewport with an 8px edge.' },
  { name: 'position-try-fallbacks', description: 'none, so the CSS anchor fallbacks on kit menus and popovers cannot flip the computed coordinates.' },
  { name: 'min-inline-size', description: 'The trigger width with matchWidth, else cleared.' },
  { name: 'data-placement', description: 'Physical side after flip: top, bottom, left or right.' },
  { name: '--wu-anchor--ArrowX / --wu-anchor--ArrowY', description: 'Trigger center relative to the element, in px. No current panel draws an arrow.' },
];




const INTEGRATION = [
  { name: 'Nearest dialog layer', signature: 'layer.elementFor(trigger)', description: 'An overlay renders into the layer of the open dialog that contains its trigger, else the body layer, resolved when it opens.' },
  { name: 'Kit script not loaded', signature: '@wovenui/components/js', description: 'Components own state and set aria-selected, aria-current, aria-expanded, hidden and open themselves; two owners of one attribute fight.' },
  { name: 'Bundle entry', signature: '@use "@wovenui/components" with ($components: ...)', description: '@wovenui/ember/styles/index.scss loads the kit bundle once with unused components switched off; never mix it with per-component entries.' },
  { name: 'hidden on a kit part', signature: '[hidden] { display: none !important }', description: 'Core base hides every [hidden] element except hidden="until-found", so no display rule can show one.' },
  { name: 'Menus close after item handlers', signature: 'Woven::Dropdown <:menu>', description: 'The menu closes on bubbling after the item\'s own click handlers, so a LinkTo item still navigates.' },
];

const DEPENDENCIES = [
  { name: 'ember-modifier', signature: 'anchor, tooltip-fit, dialog, dialog-transition, field.linkControl', description: 'Class and function modifiers.' },
  { name: 'ember-lifeline', signature: 'runTask, cancelTask', description: 'Timers in dropdown, tooltip, notifications, dialog and dialog-transition.' },
  { name: '@ember/render-modifiers', signature: 'did-insert, did-update, will-destroy', description: 'Checkbox indeterminate sync, dropdown, popover, layer-host, segmented, tabs.' },
  { name: 'ember-truth-helpers', signature: 'eq, or, not, and', description: 'The truth helpers kit templates use.' },
  { name: '@embroider/macros', signature: 'macroCondition, isTesting', description: 'Strips the dialog test reset from production.' },
];

<template>
  {{pageTitle "Ember hosts and services"}}
  <Page
    @id="internals"
    @title="Hosts and services"
    @subtitle="Everything behind the components: the four hosts, the services they drive, and the modifiers that position and trap."
    @components="Woven::LayerHost, Woven::TooltipHost, Woven::DialogHost, Woven::ToastRegion"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        This page covers the internals of the WovenUI Ember kit. Three floating mechanisms exist: tooltip, anchored layer (menus and
        popovers) and dialogs (modal, drawer, confirm). Each is one host, one
        service and one or two modifiers. Toasts are a fourth host driven by
        the notifications service. Nothing else floats; do not add a fifth.
        The one exception is the Field help popover, a native
        <code class="wu-code">popover</code> in the browser top layer. The
        integration rules every wrapper follows are listed under Integration
        rules below.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>One mount contract: four hosts, once, in a fixed order.</span></li>
        <li><span>A layer service and anchor modifier that position any body-level panel.</span></li>
        <li><span>A tooltip service, host and fit modifier driven by data attributes.</span></li>
        <li><span>A dialog focus util plus dialog and dialog-transition modifiers shared by modal, confirm modal and drawer.</span></li>
        <li><span>A notifications service with typed toasts and a positioned region.</span></li>
      </ul>
    </Section>

    <Section @title="Mount contract" @id="mount">
      <div class="woven-example">
        <h3 class="woven-subtitle">The four hosts</h3>
        <p class="woven-note">Once, at the end of the application template, in this order. The tooltip renders into the layer, appended after any open menu, so a tooltip on a menu item paints above the menu. An app with an application.hbs template writes the same hosts without imports, as &lt;Woven::ToastRegion /&gt; and so on, after the outlet.</p>
        <div class="woven-example__preview m-block has-code">
          <Table @kind="api" @rows={{HOSTS}} />
        </div>
        {{HOSTS_LISTING}}
      </div>

      <div class="woven-example">
        <h3 class="woven-subtitle">The styles they need</h3>
        <p class="woven-note">Core with utility classes on and its CSS tooltips off, so only the tooltip host draws tooltips, then the Ember styles once. Import the stylesheet from app/app.js.</p>
        {{STYLES_LISTING}}
      </div>
    </Section>

    <Section @title="Anchored layer" @id="layer">
      <Example
        @title="Hosting a panel on the layer"
        @note="A panel renders into the layer with in-element while open and carries the anchor modifier. insertBefore=null is mandatory: without it in-element clears the host and wipes every other open panel. The dropdown and popover on this site are live examples."
        @layout="block"
        @example="internals/anchor"
      >
        <Dropdown @options={{array "Villa" "Apartment" "Townhouse"}} @placeholder="A menu hosted on the layer" />
      </Example>

      <h3 class="woven-subtitle">layer service</h3>
      <Table @kind="methods" @component="layer" />
      <h3 class="woven-subtitle">layer state</h3>
      <Table @kind="states" @component="layer" />

      <h3 class="woven-subtitle">anchor modifier arguments</h3>
      <Table @kind="args" @component="anchor" />
      <Table @kind="callbacks" @component="anchor" />
      <h3 class="woven-subtitle">What it writes on the element</h3>
      <Table @kind="classes" @rows={{ANCHOR_WRITES}} />

      <h3 class="woven-subtitle">Rules for a hosted panel</h3>
      <ul>
        <li><span>Click-outside checks both the component root and the panel.</span></li>
        <li><span>Bind keydown on the panel too; events do not bubble to the root.</span></li>
        <li><span>Escape stops propagation so a drawer underneath stays open.</span></li>
        <li><span>close() returns focus to the trigger when focus was inside the panel.</span></li>
        <li><span>Query panel children through the panel element, never the root. Tests select the panel from document.</span></li>
        <li><span>aria-controls keeps working across the portal; do not add aria-owns.</span></li>
      </ul>
    </Section>

    <Section @title="Tooltip internals" @id="tooltip-internals">
      <p class="woven-note">The host listens on the document for mouseover, mouseout, focusin, focusout, keydown (Escape) and touchstart, and on the window for scroll (capture) and resize, which hide rather than reposition. See the Tooltip page for the trigger API and live examples.</p>

      <h3 class="woven-subtitle">tooltip service</h3>
      <Table @kind="methods" @component="tooltip" />
      <h3 class="woven-subtitle">tooltip state</h3>
      <Table @kind="states" @component="tooltip" />

      <h3 class="woven-subtitle">tooltip-fit modifier</h3>
      <Table @kind="args" @component="tooltip-fit" />
      <Table @kind="states" @component="tooltip-fit" />
    </Section>

    <Section @title="Dialogs" @id="dialogs">
      <p class="woven-note">Modal, ConfirmModal and Drawer render a native <code>dialog</code> with the <code>dialog</code> modifier on it and an empty <code>.wu-layer</code> as its last child. A modal dialog makes everything outside it inert, so <code>layer.elementFor(trigger)</code> sends menus, popovers and tooltips whose trigger sits in an open dialog to that dialog's layer, else to the body layer. The drawer adds <code>dialog-transition</code> on an always-rendered marker to stay mounted through the leave animation. The <code>dialogs</code> service and <code>Woven::DialogHost</code> are documented with live examples on the Confirm dialog page.</p>

      <h3 class="woven-subtitle">dialog-focus util</h3>
      <Table @kind="methods" @component="dialog-focus" />
      <ul>
        <li><span>The Tab trap only intercepts Tab, so a panel hosted on the layer can take focus by click; on Tab inside such a panel the panel closes itself and refocuses its trigger.</span></li>
        <li><span>Positive tabindex inside a dialog is not supported: tab order is document order.</span></li>
        <li><span>Detached dialogs are swept from the stack so a dialog removed without releasing never holds the scroll lock.</span></li>
      </ul>

      <Example
        @title="dialog modifier"
        @note="On the native dialog: showModal() while open, close() when the positional flag turns false. Locks scroll, traps Tab, focuses the first control, registers the dialog's layer, cancels the cancel event (Escape) and reports it through onClose, and closes on a click outside the dialog box. Named arguments are read at event time."
        @layout="block"
        @example="internals/dialog"
      >
        <Table @kind="args" @component="dialog" />
        <Table @kind="callbacks" @component="dialog" />
      </Example>

      <Example
        @title="dialog-transition modifier"
        @note="On an always-rendered marker beside the drawer: enter and leave as run-loop tasks so tests can await them, with a style flush before the reveal and the dialog's computed transition-duration (durationFrom) timing onHidden."
        @layout="block"
        @example="internals/transition"
      >
        <Table @kind="args" @component="dialog-transition" />
        <Table @kind="callbacks" @component="dialog-transition" />
      </Example>
    </Section>

    <Section @title="Toasts" @id="toasts">
      <p class="woven-note">The region is mounted in this site's application template, so these fire for real. Success, info and warning toasts disappear after four seconds: success for a completed action (saved, sent, paid), info for neutral feedback such as a sync starting, warning for something to check that did not block the action. An error toast is sticky until dismissed, so a failure is never missed.</p>
      <Example @title="Toast types" @example="internals/toasts" />

      <Example
        @title="Sticky with manual removal"
        @note="add with duration 0 keeps a toast until remove is called with its id, for progress that ends on its own."
        @example="internals/toast-sticky"
      />

      <Example
        @title="Clear all"
        @note="clear dismisses every toast at once, for a route change or a sign-out."
        @example="internals/toast-clear"
      />

      <Example
        @title="Region position"
        @note="The region takes a corner; this site mounts it at the default. Bottom corners suit apps with a top bar full of actions."
        @layout="block"
        @example="internals/toast-position"
      >
        <Text @size="sm" @muted={{true}} @text="Positions: top-start, top-end, bottom-start, bottom-end." />
      </Example>

      <h3 class="woven-subtitle">notifications service</h3>
      <Table @kind="methods" @component="notifications" />
      <h3 class="woven-subtitle">notifications state</h3>
      <Table @kind="states" @component="notifications" />
    </Section>

    <Section @title="Icons" @id="icons">
      <p class="woven-note">Woven::Icon renders the Phosphor web font. Names matching left or right get the flip-rtl class, so switch the page to RTL and the first arrow mirrors. flip false keeps a directional icon fixed, as on the second arrow, for an arrow that points at something physical such as a map edge.</p>
      <Example @title="Directional icons" @example="internals/icon-direction" />

      <Example
        @title="Size and color"
        @note="size sets the font size and color the glyph color; both default to inheriting from the text."
        @example="internals/icon-size"
      />
      <Table @kind="args" @component="Woven::Icon" />
    </Section>

    <Section @title="Integration rules" @id="integration">
      <p class="woven-note">How the Ember kit wraps the CSS kit. The same rules apply to a port to another framework.</p>
      <Table @kind="api" @rows={{INTEGRATION}} />
    </Section>

    <Section @title="Dependencies and test hooks" @id="dependencies">
      <Table @kind="api" @rows={{DEPENDENCIES}} />
      <ul>
        <li><span>Component roots and interactive children carry data-test-* attributes: data-test-wu-* on most components, data-test-toast* on the toast region and data-test-data-table-* on the data table. Tests must not rely on any other attribute.</span></li>
        <li><span>The hooks ship in production builds. The setup sets ember-test-selectors strip: false in the EmberApp options, because stripping fails while compiling ember-table, which the kit depends on.</span></li>
        <li><span>The VARIANTS constant in -constants.js mirrors $wu-variants in the kit's _var.scss; keep both lists in sync.</span></li>
      </ul>
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The toast region is role="log" with aria-live="polite", so new toasts are announced without interrupting.</span></li>
        <li><span>The tooltip host owns role="tooltip" and aria-describedby; the dialog util owns the focus trap and restore. Components never duplicate either.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The anchor modifier resolves start and end against the trigger's computed direction and copies dir onto the panel; the tooltip host resolves once per show from the html dir.</span></li>
        <li><span>The icon component mirrors left and right names automatically; the flip rule and the name regex are the only two places to touch when the icon set changes.</span></li>
      </ul>
    </Section>
  </Page>
</template>
