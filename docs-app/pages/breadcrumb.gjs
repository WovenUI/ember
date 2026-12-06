import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const ITEM_ROWS = [
  { name: 'label', type: 'string', default: '', description: 'Visible text.' },
  { name: 'route', type: 'string', default: '', description: 'Renders a router link; takes precedence over onClick and href.' },
  { name: 'model', type: 'any', default: '', description: 'Single dynamic segment for route.' },
  { name: 'models', type: 'array', default: '', description: 'Several dynamic segments for route; takes precedence over model.' },
  { name: 'href', type: 'string', default: '"#"', description: 'Renders an anchor.' },
  { name: 'onClick', type: 'function', default: '', description: 'Renders a button instead of an anchor; takes precedence over href.' },
];

<template>
  {{pageTitle "Ember Breadcrumb component"}}
  <Page
    @id="breadcrumb"
    @title="Breadcrumb"
    @subtitle="Navigable trail to the current page."
    @components="Woven::Breadcrumb"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Breadcrumb</code> is the Ember component
        for a trail of links to the current page. By default the last item is the current page and renders as plain text
        with
        <code class="wu-code">aria-current="page"</code>. Other items render
        as router links when they carry a route, anchors when they carry an
        href, or buttons when they carry an onClick. In a page header, pass
        <code class="wu-code">@parentsOnly</code>
        so every item is a parent link and the header title names the current
        page. It renders the CSS kit
        <code class="wu-code">wu-breadcrumb</code>.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Router link, anchor or button items from one items array.</span></li>
        <li><span>Current page derived from position, or none with parentsOnly.</span></li>
        <li><span>Compact size and a slash separator.</span></li>
      </ul>
    </Section>

    <Section @title="Items" @id="items">
      <Example
        @title="Links"
        @note="Items with href render as anchors, so the trail works with the browser: hover shows the target, middle-click opens a tab."
        @layout="block"
        @example="breadcrumb/basic"
      />

      <Example
        @title="Routes, parents only"
        @note="Items with route (plus model or models) render as router links, so navigation stays in the app. With parentsOnly every item is a link and none is marked current: the form a detail page header uses."
        @layout="block"
        @example="breadcrumb/routes"
      />

      <Example
        @title="Click handlers"
        @note="Items with onClick render as buttons, for trails that drive in-app state such as a folder tree or a wizard."
        @layout="block"
        @example="breadcrumb/click"
      />

      <Example
        @title="Single item"
        @note="One item is the current page alone; render it so the header layout stays stable on top-level pages."
        @layout="block"
        @example="breadcrumb/single"
      />
    </Section>

    <Section @title="Styles" @id="styles">
      <Example
        @title="Compact"
        @note="The compact argument adds the kit sm modifier: smaller type, the form used inside a page header."
        @layout="block"
        @example="breadcrumb/compact"
      />

      <Example
        @title="Slash separator"
        @note="A separator of slash adds the kit slash modifier instead of the default chevron. Any other value keeps the chevron."
        @layout="block"
        @example="breadcrumb/slash"
      />
    </Section>

    <Section @title="Arguments" @id="arguments">
      <Table @kind="args" @component="Woven::Breadcrumb" />
      <h3 class="woven-subtitle">Item shape</h3>
      <Table @kind="args" @rows={{ITEM_ROWS}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>Renders a nav labeled "Breadcrumb" wrapping an ordered list.</span></li>
        <li><span>The current item carries aria-current="page"; separators are drawn by CSS and not read aloud.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Item spacing is inline-logical and the chevron separator mirrors, so the trail reads right to left under dir="rtl".</span></li>
      </ul>
    </Section>
  </Page>
</template>
