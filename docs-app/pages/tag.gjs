import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const CLASSES = [
  { name: 'button.wu-tag[aria-pressed]', description: 'A tag on a real button is a checkable chip; aria-pressed="true" shows the selected state.' },
];

<template>
  {{pageTitle "Ember Tag component"}}
  <Page
    @id="tag"
    @title="Tag"
    @subtitle="Compact label for categories and filters, optionally removable or selectable."
    @components="Woven::Tag"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Tag</code> is the Ember component for
        category labels and filters. It renders the CSS kit
        <code class="wu-code">wu-tag</code>
        span with an optional
        <code class="wu-code">wu-tag-remove</code>
        button. Selection is not part of the component: a selectable chip is a
        real
        <code class="wu-code">button.wu-tag</code>
        with
        <code class="wu-code">aria-pressed</code>, so it stays keyboard-operable.
        Use tags for words a user attaches to a record or a status word; use a
        Badge for a count.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Five role colors (brand, success, warning, danger, info), a gray secondary and a neutral default.</span></li>
        <li><span>One size; the kit has no tag sizes or outline style.</span></li>
        <li><span>Closable form with a labeled remove button.</span></li>
        <li><span>Disabled state disables the remove button and blocks the remove callback.</span></li>
        <li><span>Checkable chip groups on native buttons with aria-pressed.</span></li>
      </ul>
    </Section>

    <Section @title="Variants" @id="variants">
      <ul>
        <li><span><strong>Default (no variant)</strong>: neutral tag for categories that carry no judgment.</span></li>
        <li><span><strong>Brand</strong>: the category the user is filtering by or has just added.</span></li>
        <li><span><strong>Secondary</strong>: the kit gray hue, a second neutral tone to tell two kinds of tag apart on one row.</span></li>
        <li><span><strong>Success</strong>: positive states such as verified, paid, furnished.</span></li>
        <li><span><strong>Warning</strong>: states that need a look, such as expiring or unverified.</span></li>
        <li><span><strong>Danger</strong>: states that block or fail, such as blacklisted or overdue.</span></li>
        <li><span><strong>Info</strong>: descriptive metadata such as source or channel.</span></li>
      </ul>
      <Example @example="tag/variants" />
    </Section>

    <Section @title="Content" @id="content">
      <Example
        @title="Block content"
        @note="A block replaces text, for an icon before the label. The icon is decorative next to the word, so it is hidden from assistive technology."
        @example="tag/block"
      />
    </Section>

    <Section @title="Removal" @id="removal">
      <Example
        @title="Closable"
        @note="Adds a labeled remove button and reports through onClose; the caller drops the tag from its list. For editable attribute sets and active filter chips."
        @example="tag/closable"
      />

      <Example
        @title="Disabled"
        @note="Keeps the tag visible but disables the remove button and blocks the callback, for tags the current user may not change."
        @example="tag/disabled"
      />
    </Section>

    <Section @title="Selectable chips" @id="chips">
      <Example
        @title="Chip group"
        @note="Multi-select filters built on native button.wu-tag elements; aria-pressed drives both the kit selected look (brand tint, ring and check mark) and the announced state. Choose this over checkboxes when the choices are short words."
        @example="tag/chips"
      />
      <Table @kind="classes" @rows={{CLASSES}} />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Tag" />
    </Section>

    <Section @title="Callbacks" @id="callbacks">
      <Table @kind="callbacks" @component="Woven::Tag" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::Tag" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The remove control is a native button named "Remove" plus the tag text ("Remove Closable"), or "Remove tag" without text; pass removeLabel with a block label. It carries the disabled attribute when the tag is disabled.</span></li>
        <li><span>Selectable chips are native buttons; aria-pressed is the only selected state.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Label and remove button sit in a flex row spaced by gap, so the button trails the label in both directions.</span></li>
      </ul>
    </Section>
  </Page>
</template>
