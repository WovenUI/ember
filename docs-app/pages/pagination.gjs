import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Ember Pagination component"}}
  <Page
    @id="pagination"
    @title="Pagination"
    @subtitle="Page list with status text and an optional per-page select."
    @components="Woven::Pagination"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Pagination</code> is the Ember component
        for paging through a long list. It derives the page list from page,
        per-page and total: up to seven pages in full, otherwise first, last,
        the current page and one neighbor on each side with ellipses between.
        It reports only valid whole page numbers, so the page callback can
        trust what it receives. It renders the CSS kit
        <code class="wu-code">wu-pagination</code>: page buttons are kit
        <code class="wu-code">wu-btn</code> in a
        <code class="wu-code">wu-pagination-list</code>, and the page size is
        a native
        <code class="wu-code">wu-select</code>.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Compact page list with ellipses for long ranges.</span></li>
        <li><span>Status text ("1-50 of 430") derived from the inputs.</span></li>
        <li><span>Per-page select rendered only when a per-page callback is given; 50, 100 and 250 by default.</span></li>
        <li><span>Kit sm (default) and lg sizes; previous and next overrides for step-only data sources.</span></li>
      </ul>
    </Section>

    <Section @title="Examples" @id="examples">
      <Example
        @title="Default"
        @note="Page list and status only. Choose this when the page size is fixed by the route."
        @layout="block"
        @example="pagination/basic"
      />

      <Example
        @title="Per-page select"
        @note="Passing a limit callback renders the select with the default choices 50, 100 and 250; reset the page to 1 when the size changes."
        @layout="block"
        @example="pagination/per-page"
      />

      <Example
        @title="Custom choices"
        @note="The perPageOptions argument replaces the default choices, here 10, 20 and 30."
        @layout="block"
        @example="pagination/per-page-options"
      />

      <Example
        @title="Sizes"
        @note="From top to bottom: xs, sm, no size and lg. The default is kit sm, and xs renders sm too, since the kit has no smaller step. Kit lg scales the buttons, ellipsis, total text and page size select together."
        @layout="stack"
        @example="pagination/sizes"
      />

      <Example
        @title="Long range"
        @note="Past seven pages the list collapses to first, the current page with one neighbor on each side, and last, with ellipses between."
        @layout="block"
        @example="pagination/long-range"
      />

      <Example
        @title="Step overrides"
        @note="onPrevious and onNext replace the step logic for a data source that only knows how to move one page at a time, for example a cursor-based API."
        @layout="block"
        @example="pagination/steps"
      />

      <Example
        @title="Centered (optional)"
        @note="The kit starts the row at the inline start and wraps it on narrow screens. To center it, the host adds the core classes flex center to the component, or one CSS line: justify-content: center."
        @layout="block"
        @example="pagination/centered"
      />

      <Example
        @title="Empty"
        @note="A total of 0 reports 0 results with both steps disabled; keep the component mounted so the layout does not jump when rows arrive."
        @layout="block"
        @example="pagination/empty"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Pagination" />
    </Section>

    <Section @title="Callbacks" @id="callbacks">
      <Table @kind="callbacks" @component="Woven::Pagination" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>Renders a nav labeled "Pagination". Previous and next are icon buttons labeled "Previous page" and "Next page" and carry the disabled attribute at the range ends.</span></li>
        <li><span>The current page button has aria-current="page".</span></li>
        <li><span>The per-page select sits inside the kit wu-pagination-size label, so its visible "per page" text names it.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The kit draws the previous and next arrows to follow the reading direction, so they mirror under dir="rtl" with no flip rule; the list reads right to left.</span></li>
      </ul>
    </Section>
  </Page>
</template>
