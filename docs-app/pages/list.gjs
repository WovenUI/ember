import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const CLASSES = [
  { name: 'wu-list divided', description: 'Line between list rows.' },
  { name: 'wu-desc-list divided', description: 'Lines between the term and description pairs.' },
  { name: 'wu-desc-list bordered', description: 'Table look: lines around every cell, terms on the alternate background.' },
  { name: 'wu-desc-list columns', description: 'Several pairs per row.' },
];

<template>
  {{pageTitle "Ember List component"}}
  <Page
    @id="list"
    @title="List and Description list"
    @subtitle="Ordered, unordered and term/description lists from data or markup."
    @components="Woven::List, Woven::DescList"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::List</code> and
        <code class="wu-code">Woven::DescList</code> are the Ember components
        for plain lists and term and description lists. Both render from an
        <code class="wu-code">@items</code>
        array or from a block of hand-written items. The data form is quickest
        for plain text; the block form is for items that hold badges, links or
        other components. They render the CSS kit
        <code class="wu-code">wu-list</code>
        and
        <code class="wu-code">wu-desc-list</code>. For rows with actions use
        ListItem.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Ordered or unordered rows without markers; compact and divided styles.</span></li>
        <li><span>Items as strings or label/icon objects.</span></li>
        <li><span>Description list stacked, horizontal, divided, bordered or in columns.</span></li>
        <li><span>Block form for custom item markup.</span></li>
      </ul>
    </Section>

    <Section @title="List: data" @id="list-data">
      <Example
        @title="Strings"
        @note="An array of strings becomes one row per string. The quickest way to show a few facts."
        @layout="stack"
        @example="list/strings"
      />

      <Example
        @title="Objects with icons"
        @note="Objects with label and icon put an aria-hidden glyph before each title."
        @layout="stack"
        @example="list/icons"
      />

      <Example
        @title="Block items"
        @note="Write the li elements yourself with the kit parts when items need a second line, a tag or a link. wu-list-body grows between leading and trailing content."
        @layout="block"
        @example="list/block"
      />
    </Section>

    <Section @title="List: styles" @id="list-styles">
      <Example
        @title="Ordered"
        @note="Rendered as an ol so the order is announced; the kit shows no numbers."
        @layout="stack"
        @example="list/ordered"
      />

      <Example
        @title="Divided"
        @note="The kit divided modifier has no argument; pass it as a class for a line between rows."
        @layout="stack"
        @example="list/divided"
      />

      <Example
        @title="Compact"
        @note="Kit sm: tighter row padding for sidebars and dense summaries."
        @layout="stack"
        @example="list/compact"
      />

      <h3 class="woven-subtitle">List arguments</h3>
      <Table @kind="args" @component="Woven::List" />
      <h3 class="woven-subtitle">List blocks</h3>
      <Table @kind="blocks" @component="Woven::List" />
    </Section>

    <Section @title="Description list" @id="desc-list">
      <Example
        @title="Stacked"
        @note="Term above description, for detail panels read top to bottom."
        @layout="stack"
        @example="list/desc"
      />

      <Example
        @title="Horizontal"
        @note="Term beside description in two columns, for wider summaries."
        @layout="stack"
        @example="list/desc-horizontal"
      />

      <Example
        @title="Bordered"
        @note="The kit bordered modifier, passed as a class: a table look with terms on the alternate background."
        @layout="stack"
        @example="list/desc-bordered"
      />

      <Example
        @title="Columns"
        @note="The kit columns modifier, passed as a class: several pairs per row."
        @layout="block"
        @example="list/desc-columns"
      />

      <Example
        @title="Block groups"
        @note="Write the groups yourself when a description holds a tag or a link; wrap each pair in a div."
        @layout="stack"
        @example="list/desc-block"
      />

      <h3 class="woven-subtitle">Description list arguments</h3>
      <Table @kind="args" @component="Woven::DescList" />
      <h3 class="woven-subtitle">Description list blocks</h3>
      <Table @kind="blocks" @component="Woven::DescList" />
      <h3 class="woven-subtitle">Raw classes</h3>
      <Table @kind="classes" @rows={{CLASSES}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>Real ul, ol and dl elements; lists carry role="list" so semantics survive without markers.</span></li>
        <li><span>Item icons are aria-hidden; the label carries the meaning.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Rows are flex containers and the horizontal description layout is a grid, so both mirror with the reading direction.</span></li>
      </ul>
    </Section>
  </Page>
</template>
