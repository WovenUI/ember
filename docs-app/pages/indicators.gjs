import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Ember Dot, Spinner and Skeleton components"}}
  <Page
    @id="indicators"
    @title="Dot, Spinner, Skeleton"
    @subtitle="Presence, loading and placeholder indicators."
    @components="Woven::Dot, Woven::Spinner, Woven::Skeleton"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Dot</code>,
        <code class="wu-code">Woven::Spinner</code> and
        <code class="wu-code">Woven::Skeleton</code> are the Ember components
        for status and loading indicators: three stateless indicators on the
        CSS kit
        <code class="wu-code">wu-dot</code>,
        <code class="wu-code">wu-spinner</code>
        and
        <code class="wu-code">wu-skeleton</code>. A dot marks presence or status beside
        text, a spinner marks an in-flight request, and a skeleton holds the
        shape of content that has not arrived yet. Use a skeleton when the
        layout is known and a spinner when it is not.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Dot: five role colors with a shape per status, one size, optional pulse.</span></li>
        <li><span>Spinner: current text color, three sizes, announced as a status region.</span></li>
        <li><span>Skeleton: text, circle and block shapes, fractional widths, multi-line groups, a shimmer whenever the user allows motion.</span></li>
        <li><span>Every animation honors prefers-reduced-motion.</span></li>
      </ul>
    </Section>

    <Section @title="Dot variants" @id="dot-variants">
      <p class="woven-note">
        The kit draws a shape per status, so color is not the only signal.
      </p>
      <ul>
        <li><span><strong>Default (no variant)</strong>: a neutral marker for a bullet-like separator or an unknown state. The secondary variant renders the same.</span></li>
        <li><span><strong>Brand</strong>: the item that is current or selected.</span></li>
        <li><span><strong>Success</strong>: online, active, healthy. Drawn with a check shape.</span></li>
        <li><span><strong>Warning</strong>: degraded, pending, expiring. Drawn as a triangle.</span></li>
        <li><span><strong>Danger</strong>: offline, failed, overdue. Drawn as an octagon.</span></li>
        <li><span><strong>Info</strong>: an informational marker such as a channel or source.</span></li>
      </ul>
      <Example @example="indicators/dots" />
    </Section>

    <Section @title="Dot decoration" @id="dot-sizes">
      <Example
        @title="Pulse"
        @note="A fading ring for live activity: recording, streaming, an incoming call. Only plays when the user allows motion."
        @example="indicators/dot-pulse"
      />

      <h3 class="woven-subtitle">Dot arguments</h3>
      <Table @kind="args" @component="Woven::Dot" />
    </Section>

    <Section @title="Spinner color" @id="spinner-variants">
      <Example
        @title="Current text color"
        @note="The kit spinner has no color argument; it draws in the current text color, so set the color on a wrapper."
        @example="indicators/spinner-color"
      />
    </Section>

    <Section @title="Spinner sizes" @id="spinner-sizes">
      <ul>
        <li><span><strong>Small (sm)</strong>: table cells, list rows and inside buttons. The xs size also renders small.</span></li>
        <li><span><strong>Default</strong>: cards and panels.</span></li>
        <li><span><strong>Large (lg)</strong>: a thicker band for page-level and empty-state loading. The xl size also renders large.</span></li>
      </ul>
      <Example @example="indicators/spinner-sizes" />

      <h3 class="woven-subtitle">Spinner arguments</h3>
      <Table @kind="args" @component="Woven::Spinner" />
    </Section>

    <Section @title="Skeleton shapes" @id="skeleton-shapes">
      <ul>
        <li><span><strong>Text</strong>: one line of body text, 1em high. The title shape renders the same.</span></li>
        <li><span><strong>Circle</strong>: an avatar or icon placeholder.</span></li>
        <li><span><strong>Block (no shape)</strong>: the kit default block, 6rem high, for an image or a chart. The rect shape renders the same.</span></li>
      </ul>
      <Example @layout="stack" @example="indicators/skeleton-shapes" />
    </Section>

    <Section @title="Skeleton widths and lines" @id="skeleton-widths">
      <p class="woven-note">
        The width argument takes 25, 50, 75 or full: 25 for a short value such
        as a date or a count, 50 for a name or a title, 75 for a sentence, full
        for a paragraph line or a full-width block.
      </p>
      <Example @layout="block" @example="indicators/skeleton-widths" />

      <Example
        @title="Multiple lines"
        @note="A lines value above 1 renders a group of kit text lines; the kit makes the last one shorter, standing in for a paragraph."
        @layout="block"
        @example="indicators/skeleton-lines"
      />

      <Example
        @title="Composed placeholder"
        @note="Combine shapes to mirror the real layout: a circle for the avatar, a short line, then text lines. Mark the loading region aria-busy with hidden Loading text, and swap it for the content in place so nothing jumps."
        @layout="block"
        @example="indicators/skeleton-composed"
      />

      <h3 class="woven-subtitle">Skeleton arguments</h3>
      <Table @kind="args" @component="Woven::Skeleton" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>Spinner renders role="status" with the label "Loading"; pass aria-label to describe what is loading.</span></li>
        <li><span>Dot is a span with no role; pass aria-hidden="true" and pair it with visible text. Skeleton is aria-hidden; set aria-busy on the loading region and remove the skeleton once real content renders.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Dot and spinner are symmetric. The skeleton shimmer and the shorter last text line come from the kit.</span></li>
      </ul>
    </Section>
  </Page>
</template>
