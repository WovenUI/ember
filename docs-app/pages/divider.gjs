import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Ember Divider component"}}
  <Page
    @id="divider"
    @title="Divider"
    @subtitle="Horizontal or vertical rule, plain, dashed or labeled."
    @components="Woven::Divider"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Divider</code> is the Ember component for
        a separator with an optional label, on the CSS kit
        <code class="wu-code">wu-divider</code>: a bare divider is an
        <code class="wu-code">hr</code>, a labeled one a div whose text sits
        between two lines. The horizontal form takes the
        full inline size and splits groups of content; the vertical form
        stretches to the height of its flex row and splits controls in a
        toolbar. Prefer spacing over a divider when the groups are already
        visually distinct.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Solid or dashed line.</span></li>
        <li><span>Centered label from an argument or a block.</span></li>
        <li><span>Vertical variant for toolbars and inline groups.</span></li>
      </ul>
    </Section>

    <Section @title="Line styles" @id="styles">
      <ul>
        <li><span><strong>Solid (the default)</strong>: the rule between sections of a card or form.</span></li>
        <li><span><strong>Dashed</strong>: a softer break for optional or draft content, such as between saved and unsaved items.</span></li>
      </ul>
      <Example @layout="block" @example="divider/line-styles" />
    </Section>

    <Section @title="Labels" @id="labels">
      <Example
        @title="Centered label"
        @note="Short text on the line, for alternatives such as OR between two sign-in methods."
        @layout="block"
        @example="divider/label"
      />

      <Example
        @title="Block label"
        @note="A block replaces the label text, for an icon beside the words. The icon is decorative next to the words, so it is hidden from assistive technology."
        @layout="block"
        @example="divider/block"
      />
    </Section>

    <Section @title="Orientation" @id="orientation">
      <Example
        @title="Vertical"
        @note="An hr with aria-orientation vertical, which the kit stretches to the height of a flex row to split inline items. It has no label form."
        @layout="block"
        @example="divider/vertical"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Divider" />
    </Section>

    <Section @title="Blocks" @id="blocks">
      <Table @kind="blocks" @component="Woven::Divider" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>A bare divider is an hr, which has the separator role; vertical sets aria-orientation. A labeled divider is a div whose label is read as page text.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The label is centered and the lines are drawn on both sides, so nothing changes with direction.</span></li>
      </ul>
    </Section>
  </Page>
</template>
