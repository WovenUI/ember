import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const CLASSES = [
  { name: 'wu-info-row total', description: 'Strong line above, regular label text and a larger value.' },
  { name: 'wu-card-link', description: 'Link stretched over the whole card; put it on the one real link, usually in the title.' },
];

<template>
  {{pageTitle "Ember Card component"}}
  <Page
    @id="card"
    @title="Card, Stat, Info row, List item"
    @subtitle="Surfaces and rows that group related content."
    @components="Woven::Card, Woven::Stat, Woven::InfoRow, Woven::ListItem"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Card</code> is the Ember component for the
        CSS kit <code class="wu-code">wu-card</code>, with optional header, body
        and footer parts. Stat is one figure
        (<code class="wu-code">wu-stat</code>), InfoRow a label and value line
        (<code class="wu-code">wu-info-row</code>), and ListItem a
        <code class="wu-code">wu-list-item</code>
        row with main content and trailing actions. Kit parts are thin: a stat
        is not a card, so pages put a stat inside a card. Reach for Panel
        instead of Card for a flat settings or data region.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Card header from arguments or a named block; body from a named or default block; footer slot.</span></li>
        <li><span>One card look; the kit has no compact, flat, raised, accent or selected styles.</span></li>
        <li><span>Stat with label, value and change line; success or danger change line; three value sizes; link modes.</span></li>
        <li><span>InfoRow value from an argument or a block.</span></li>
        <li><span>ListItem with main and actions slots.</span></li>
      </ul>
    </Section>

    <Section @title="Card: header and slots" @id="card-slots">
      <Example
        @title="Title"
        @note="A title alone renders the header; the default block becomes the body. The everyday card."
        @example="card/title"
      />

      <Example
        @title="Title and subtitle"
        @note="The subtitle carries a secondary fact under the title, such as the unit or the period."
        @example="card/subtitle"
      />

      <Example
        @title="Header block"
        @note="Replaces the title area with your own markup when the header needs a badge, an avatar or a menu."
        @example="card/header-block"
      />

      <Example
        @title="Body and footer blocks"
        @note="Named body and footer slots give actions a fixed place at the bottom; the footer aligns them to the end."
        @example="card/slots"
      />
    </Section>

    <Section @title="Card: link and reference" @id="card-link">
      <Example
        @title="Whole card as a link"
        @note="Put the kit wu-card-link class on the one real link, usually in the title; it stretches over the whole card while other controls stay clickable above it."
        @example="card/linked"
      />

      <h3 class="woven-subtitle">Card arguments</h3>
      <Table @kind="args" @component="Woven::Card" />
      <h3 class="woven-subtitle">Card blocks</h3>
      <Table @kind="blocks" @component="Woven::Card" />
    </Section>

    <Section @title="Stat" @id="stat">
      <h3 class="woven-subtitle">Variants</h3>
      <ul>
        <li><span><strong>Default</strong>: a neutral, muted change line for a figure with no judgment, such as a total count. Any variant other than success or danger renders the same.</span></li>
        <li><span><strong>Success</strong>: the change line turns success, for a figure that is on target.</span></li>
        <li><span><strong>Danger</strong>: the change line turns danger, for a figure that needs action.</span></li>
      </ul>
      <Example @example="card/stat-variants" />

      <Example
        @title="Stat inside a card"
        @note="The kit stat is a value and a label, not a tile. Compose it inside a Card for a KPI tile."
        @example="card/stat-in-card"
      />

      <Example
        @title="Sizes"
        @note="Kit sm and lg change the value size."
        @example="card/stat-sizes"
      />

      <Example
        @title="Link"
        @note="With route the stat renders as a LinkTo, and with href as an anchor, for a figure that opens its list."
        @example="card/stat-route"
      />

      <Example
        @title="Label and value only"
        @note="Icon and delta are optional; the value is always rendered."
        @example="card/stat-bare"
      />

      <h3 class="woven-subtitle">Stat arguments</h3>
      <Table @kind="args" @component="Woven::Stat" />
      <h3 class="woven-subtitle">Stat blocks</h3>
      <Table @kind="blocks" @component="Woven::Stat" />
    </Section>

    <Section @title="Info row" @id="info-row">
      <Example
        @title="Label and value"
        @note="One fact per row inside a card, for summaries and detail panels."
        @layout="block"
        @example="card/info-row"
      />

      <Example
        @title="Block value"
        @note="A block replaces the plain value with a badge, a link or a button."
        @layout="block"
        @example="card/info-row-block"
      />

      <Example
        @title="Total row"
        @note="The total modifier has no argument: a strong line above and a larger value."
        @layout="block"
        @example="card/info-row-total"
      />

      <h3 class="woven-subtitle">Info row arguments</h3>
      <Table @kind="args" @component="Woven::InfoRow" />
      <h3 class="woven-subtitle">Info row blocks</h3>
      <Table @kind="blocks" @component="Woven::InfoRow" />
    </Section>

    <Section @title="List item" @id="list-item">
      <Example
        @title="Main and actions"
        @note="A row with content that fills and controls that trail, for pick lists and assignment panels."
        @layout="block"
        @example="card/list-item"
      />

      <h3 class="woven-subtitle">List item blocks</h3>
      <Table @kind="blocks" @component="Woven::ListItem" />
    </Section>

    <Section @title="Raw classes" @id="classes">
      <p class="woven-note">Modifiers the stylesheets ship with no matching argument. Pass them through <code>class</code>.</p>
      <Table @kind="classes" @rows={{CLASSES}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The card title is an h3. Keep one h2 above a group of cards so the heading outline stays in order.</span></li>
        <li><span>A linked card keeps one real link (wu-card-link), so keyboard and screen reader users get a single named target.</span></li>
        <li><span>Keep the signed number as text in the stat change line; color never replaces it.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Header, InfoRow and ListItem are flex rows with logical gaps, so labels lead and actions trail in both directions.</span></li>
      </ul>
    </Section>
  </Page>
</template>
