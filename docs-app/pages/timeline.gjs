import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';


<template>
  {{pageTitle "Ember Timeline component"}}
  <Page
    @id="timeline"
    @title="Timeline"
    @subtitle="Vertical sequence of events with colored markers."
    @components="Woven::Timeline, Woven::TimelineItem"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Timeline</code> and
        <code class="wu-code">Woven::TimelineItem</code> are the Ember
        components for a sequence of events. Timeline renders the CSS kit
        <code class="wu-code">wu-timeline</code>
        ordered list; each TimelineItem is a
        <code class="wu-code">wu-timeline-item</code>
        with a marker, a rail to the next item, a title, a time line and text.
        Titles are paragraphs, not headings. Use it for activity logs and order
        histories. Woven::Timeline takes no arguments.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Five marker role colors; success, warning and danger also change the shape.</span></li>
        <li><span>Progress rail from one active item.</span></li>
        <li><span>Title, timestamp, description and meta line per item.</span></li>
        <li><span>Block content and icon slot per item.</span></li>
      </ul>
    </Section>

    <Section @title="Items" @id="items">
      <Example
        @title="Title, timestamp, description, meta"
        @note="The full item: a heading row with the time, body text, and a small meta line for the actor."
        @layout="block"
        @example="timeline/basic"
      />

      <Example
        @title="Icon and block content"
        @note="The icon slot puts a glyph before the title; block content replaces the description for tags and links."
        @layout="block"
        @example="timeline/blocks"
      />
    </Section>

    <Section @title="States" @id="states">
      <Example
        @title="Progress rail"
        @note="active sets aria-current step on one item, and the kit turns the list into a progress rail: earlier items filled, the current one ringed, later ones hollow. Say completed in the item text too, since the fill is visual only."
        @layout="block"
        @example="timeline/progress"
      />
    </Section>

    <Section @title="Marker variants" @id="variants">
      <p class="woven-note">
        <code class="wu-code">@variant</code> sets the marker color. Success,
        warning and danger also change its shape.
      </p>
      <ul>
        <li><span><strong>Brand</strong>: a milestone the user set, such as a viewing.</span></li>
        <li><span><strong>Success</strong>: a step that completed well, such as payment received or a lease signed. The kit draws a check.</span></li>
        <li><span><strong>Warning</strong>: a step that needs attention, such as a reminder sent or a check due. The kit draws a triangle.</span></li>
        <li><span><strong>Danger</strong>: a failure, such as a bounced check or a rejected request. The kit draws an octagon.</span></li>
        <li><span><strong>Info</strong>: a note or message.</span></li>
      </ul>
      <Example @layout="block" @example="timeline/variants" />
    </Section>


    <Section @title="Arguments" @id="arguments">
      <h3 class="woven-subtitle">Woven::TimelineItem</h3>
      <Table @kind="args" @component="Woven::TimelineItem" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::TimelineItem" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>Renders an ol of li items, so order and count are announced.</span></li>
        <li><span>Marker and rail are drawn in CSS and the icon is aria-hidden; state is conveyed by the title and description text. The active item carries aria-current="step".</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The kit places the rail and markers on the inline-start edge, so the timeline hangs from the right under dir="rtl".</span></li>
      </ul>
    </Section>
  </Page>
</template>
