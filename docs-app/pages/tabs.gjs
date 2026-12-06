import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Ember Tabs component"}}
  <Page
    @id="tabs"
    @title="Tabs"
    @subtitle="Tab list with an optional panel, controlled or uncontrolled."
    @components="Woven::Tabs"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Tabs</code> is the Ember component for a
        tab list that navigates between panels of content. Pass
        <code class="wu-code">@activeTab</code>
        to control the selection from outside, or omit it and the component
        keeps its own. The block receives the active id so one template can
        render every panel. For a control that sets a value rather than
        showing a panel, use Segmented. It renders the CSS kit
        <code class="wu-code">wu-tabs</code>; the kit script is not loaded, so
        the component sets aria-selected and tabindex itself. Counts render as
        a kit
        <code class="wu-code">wu-badge</code>.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Kit line (default), boxed and card styles through underline, pills and enclosed; vertical layout. No sizes.</span></li>
        <li><span>Icons and counts per tab; disabled tabs are skipped by the keyboard.</span></li>
        <li><span>Roving tabindex with arrow, Home and End keys.</span></li>
        <li><span>Controlled and uncontrolled modes.</span></li>
      </ul>
    </Section>

    <Section @title="Modes" @id="modes">
      <Example
        @title="Controlled with panel"
        @note="The example keeps activeTab in its own tracked state and onChange writes it back, so a route can put the tab in a query param. Icons, counts and a disabled tab are declared on the items."
        @layout="block"
        @example="tabs/controlled"
      />

      <Example
        @title="Uncontrolled"
        @note="Without activeTab the component starts on the first enabled tab and keeps its own state. Fine for local panels that nothing else needs to know about."
        @layout="block"
        @example="tabs/uncontrolled"
      />

      <Example
        @title="List only"
        @note="Without a block only the tab list renders; the page shows the content elsewhere, for example a routed outlet."
        @layout="block"
        @example="tabs/list-only"
      />

      <Example
        @title="Custom icons with the :icon slot"
        @note="Icons come from the tab objects, so the :icon block yields the tab back and the host decides what to draw per tab. Without the block, tab.icon renders as a Phosphor name."
        @layout="block"
        @example="tabs/icon-slot"
      />
    </Section>

    <Section @title="Variants" @id="variants">
      <p class="woven-note">The variant names map to the kit styles. From top to bottom:</p>
      <ul>
        <li><span>Underline adds no modifier: the kit default line style, a bar under the active tab, for page-level sections. Any other value renders the same.</span></li>
        <li><span>Pills adds the kit boxed modifier: tabs and panel inside one bordered box, for compact switchers inside cards.</span></li>
        <li><span>Enclosed adds the kit card modifier: joined tab boxes, and the selected tab opens into the framed panel below.</span></li>
      </ul>
      <Example @layout="block" @example="tabs/variants" />
    </Section>

    <Section @title="Layouts" @id="layouts">
      <Example
        @title="Vertical"
        @note="The list stacks on the inline-start side with the selected bar on its inline-end edge, and arrow keys switch to up and down. For long lists of sections in a settings area."
        @layout="block"
        @example="tabs/vertical"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Tabs" />
    </Section>

    <Section @title="Callbacks" @id="callbacks">
      <Table @kind="callbacks" @component="Woven::Tabs" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::Tabs" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The list has role="tablist" with aria-orientation; each tab is a button with role="tab" and aria-selected.</span></li>
        <li><span>Only the active tab is in the tab order; arrows, Home and End move between enabled tabs and focus follows selection.</span></li>
        <li><span>The panel has role="tabpanel" and tabindex="0" so it can be reached from the list.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Horizontal arrow keys follow the reading direction: under dir="rtl" ArrowLeft moves forward and ArrowRight moves back.</span></li>
        <li><span>Layout uses logical properties; the vertical variant keeps the list on the inline-start side.</span></li>
      </ul>
    </Section>
  </Page>
</template>
