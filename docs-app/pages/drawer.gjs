import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';


<template>
  {{pageTitle "Ember Drawer component"}}
  <Page
    @id="drawer"
    @title="Drawer"
    @subtitle="Native dialog docked to an edge, sliding in over a backdrop and out again."
    @components="Woven::Drawer"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Drawer</code> is the Ember component for a
        panel docked to an edge of the screen. It is a native dialog with the
        modal's mechanics (showModal,
        focus trap, scroll lock, Escape as the cancel event). The kit slides
        it in and out; the component stays mounted through the slide out and
        reports
        <code class="wu-code">@onClosed</code>
        afterwards, timed as run-loop tasks so tests can await it. It renders
        the CSS kit
        <code class="wu-code">wu-drawer</code>
        and ends with its own empty
        <code class="wu-code">wu-layer</code>; menus, popovers and tooltips
        inside it resolve that layer through the layer service (nearest open
        dialog), so they stay interactive while the page behind is inert. Use it for edit
        forms beside a list, where the user wants to keep the list in sight.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Docks to the inline end, the inline start or the bottom; three widths, wide by default.</span></li>
        <li><span>Enter and leave transitions with a closed callback after the animation.</span></li>
        <li><span>Backdrop click and Escape, each switchable; Escape inside a menu or popover stays there.</span></li>
        <li><span>Header, body and footer slots, or a custom header block.</span></li>
      </ul>
    </Section>

    <Section @title="Placements" @id="placements">
      <p class="woven-note">
        Each button opens the same filter drawer from a different edge; the
        tracked value names the placement that is open. The body holds a
        dropdown: open it and press Escape, the menu closes and the drawer
        stays.
      </p>
      <ul>
        <li><span><strong>end</strong>: slides from the inline end; the default, for edit forms and detail panels beside a list.</span></li>
        <li><span><strong>start</strong>: slides from the inline start, mirroring a navigation sidebar.</span></li>
        <li><span><strong>bottom</strong>: rises from the bottom, the sheet pattern on phones.</span></li>
      </ul>
      <Example @example="drawer/placements" />
    </Section>

    <Section @title="Sizes" @id="sizes">
      <p class="woven-note">
        <code class="wu-code">@size</code> sets the width of a side drawer.
      </p>
      <ul>
        <li><span><strong>sm</strong>: kit sm (18rem), a narrow panel for short forms.</span></li>
        <li><span><strong>md</strong>: no modifier, the kit default width (24rem), for filter panels.</span></li>
        <li><span><strong>lg</strong>: kit lg (32rem), for edit forms and previews; the default when no size is given.</span></li>
      </ul>
      <Example @example="drawer/sizes" />
    </Section>

    <Section @title="Slots" @id="slots">
      <Example
        @title="Body, footer and onClosed"
        @note="The body holds the form, the footer its actions, and onClosed fires after the slide out so state can reset without flashing. The drawers above share this body."
        @layout="block"
        @example="drawer/basic"
      />

      <Example
        @title="Header block"
        @note="Replaces the whole header, close button included; put the yielded id on your heading so the dialog keeps its accessible name."
        @example="drawer/header"
      />
    </Section>

    <Section @title="Dismissal" @id="dismissal">
      <Example
        @title="Backdrop click ignored"
        @note="closeOnBackdrop false protects a long form from a stray click on the page behind it."
        @example="drawer/no-backdrop"
      />

      <Example
        @title="Escape ignored"
        @note="closeOnEsc false for a drawer that owns an in-progress save; pair it with a disabled close while busy."
        @example="drawer/no-esc"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Drawer" />
    </Section>

    <Section @title="Callbacks" @id="callbacks">
      <Table @kind="callbacks" @component="Woven::Drawer" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::Drawer" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>A native dialog opened with showModal(), labeled by the title; the same focus trap, first-control focus and focus restore as the modal.</span></li>
        <li><span>The browser sends Escape to the topmost dialog only, so a confirm modal opened from inside it takes precedence; Escape inside a menu or popover is canceled there.</span></li>
        <li><span>The slide is skipped under prefers-reduced-motion, and the leave wait follows the dialog's own transition time.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>start and end are logical edges; the kit mirrors the slide under dir="rtl", so the panel always enters from its own edge.</span></li>
      </ul>
    </Section>
  </Page>
</template>

