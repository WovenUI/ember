import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Ember Empty state component"}}
  <Page
    @id="empty-state"
    @title="Empty state"
    @subtitle="Placeholder for a list or region with nothing to show yet."
    @components="Woven::EmptyState"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::EmptyState</code> is the Ember component
        for a region with nothing to show yet. It explains why the region is
        empty and what to do next. It
        renders the CSS kit
        <code class="wu-code">wu-empty-state</code>: an icon slot, title,
        description and an actions row, centered in its container. Show it in place of the list, never beside it, and give
        it the primary next step whenever one exists.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Icon from an argument or a block.</span></li>
        <li><span>Default and small sizes; dashed border.</span></li>
        <li><span>Actions slot for the next step.</span></li>
      </ul>
    </Section>

    <Section @title="Content" @id="content">
      <Example
        @title="Icon, title, description"
        @note="The base form for a first-run screen: what is missing and why."
        @layout="block"
        @example="empty-state/basic"
      />

      <Example
        @title="With an action"
        @note="The actions slot holds the next step, so an empty list becomes the place where the first record is created."
        @layout="block"
        @example="empty-state/actions"
      />

      <Example
        @title="Icon block"
        @note="A block in the kit wu-empty-state-icon slot for a Phosphor icon instead of a glyph. Without @icon or a block the slot is not rendered."
        @layout="block"
        @example="empty-state/icon-block"
      />
    </Section>

    <Section @title="Sizes" @id="sizes">
      <Example
        @title="Small"
        @note="Kit sm, for use inside a card, panel or table: a filtered list with no matches, where the surrounding controls stay visible. @size xs renders the same; any other size renders the default."
        @layout="block"
        @example="empty-state/sm"
      />

    </Section>

    <Section @title="Layouts" @id="layouts">
      <Example
        @title="Bordered"
        @note="Kit dashed: a dashed border marks the region the content will occupy, for drop zones and card bodies."
        @layout="block"
        @example="empty-state/bordered"
      />

    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::EmptyState" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::EmptyState" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The icon slot is aria-hidden; title and description are paragraphs and carry the message. The title is not a heading.</span></li>
        <li><span>Put the primary next step in the actions slot so it is reachable in reading order.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Content is centered, so nothing changes with direction. Icons named left or right in the icon block mirror automatically.</span></li>
      </ul>
    </Section>
  </Page>
</template>
