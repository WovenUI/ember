import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const TOOLBAR_CLASSES = [
  { name: 'wu-toolbar-group', description: 'Controls that stay together.' },
  { name: 'wu-toolbar-separator', description: 'Vertical line between groups; a span with aria-hidden.' },
  { name: 'wu-toolbar-end', description: 'Pushes itself and what follows to the end.' },
];

<template>
  {{pageTitle "Ember Panel component"}}
  <Page
    @id="panel"
    @title="Panel and Toolbar"
    @subtitle="Bordered content region and a horizontal control bar."
    @components="Woven::Panel, Woven::Toolbar"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Panel</code> is the Ember component for the
        CSS kit <code class="wu-code">wu-panel</code>: the same slot shape as Card with
        a flat bordered surface, for filters, settings groups and page
        sections. <code class="wu-code">Woven::Toolbar</code> renders
        <code class="wu-code">wu-toolbar</code>, a wrapping row; its groups,
        separators and end group are bare elements with kit classes. Put a toolbar above a list and a panel around a form.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Panel header from a title or a block; body and footer slots.</span></li>
        <li><span>One flat panel look; the kit has no compact, raised or interactive styles.</span></li>
        <li><span>Toolbar with a boxed style, a smaller gap, separators and an end group.</span></li>
      </ul>
    </Section>

    <Section @title="Panel: header and slots" @id="panel-slots">
      <Example
        @title="Title"
        @note="A title renders the header; the default block is the body. The usual form container."
        @example="panel/title"
      />

      <Example
        @title="No header"
        @note="Without a title there is no header at all, just the padded surface, for a block of related controls."
        @example="panel/plain"
      />

      <Example
        @title="Header block"
        @note="Custom header markup when the title needs a count or a control beside it."
        @example="panel/header-block"
      />

      <Example
        @title="Body and footer blocks"
        @note="Named slots give a form its action row at the bottom of the panel."
        @layout="block"
        @example="panel/slots"
      />
    </Section>

    <Section @title="Panel: reference" @id="panel-styles">
      <h3 class="woven-subtitle">Panel arguments</h3>
      <Table @kind="args" @component="Woven::Panel" />
      <h3 class="woven-subtitle">Panel blocks</h3>
      <Table @kind="blocks" @component="Woven::Panel" />
    </Section>

    <Section @title="Toolbar" @id="toolbar">
      <Example
        @title="Default"
        @note="A wrapping row of controls of one height. Group related buttons; wu-toolbar-end pushes itself and what follows to the end."
        @layout="block"
        @example="panel/toolbar"
      />

      <Example
        @title="Boxed"
        @note="Border, padding and the alternate background. A separator splits groups; status displays such as badges go outside the row."
        @layout="block"
        @example="panel/toolbar-boxed"
      />

      <Example
        @title="Search input"
        @note="Size sm gives the kit's smaller gap. A bare input with an aria-label sizes to its content, up to 16rem. Never wrap it in a field: the label line pushes it below its neighbors."
        @layout="block"
        @example="panel/toolbar-search"
      />

      <h3 class="woven-subtitle">Toolbar arguments</h3>
      <Table @kind="args" @component="Woven::Toolbar" />
      <h3 class="woven-subtitle">Toolbar raw classes</h3>
      <Table @kind="classes" @rows={{TOOLBAR_CLASSES}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The panel title is an h3; keep a heading above a run of panels.</span></li>
        <li><span>Toolbar is a plain div. Add role="toolbar" only with a script that provides arrow-key focus.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The toolbar end group sits at the inline end, so trailing actions sit on the left under dir="rtl".</span></li>
      </ul>
    </Section>
  </Page>
</template>
