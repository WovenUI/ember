import { pageTitle } from 'ember-page-title';
import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';

<template>
  {{pageTitle "Ember shell"}}
  <Page
    @id="shell"
    @title="Shell"
    @subtitle="Sidebar, sidebar links and topbar: the frame around every authenticated route."
    @components="Woven::Sidebar, Woven::SidebarLink, Woven::Topbar"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Sidebar</code>,
        <code class="wu-code">Woven::SidebarLink</code> and
        <code class="wu-code">Woven::Topbar</code> are the Ember components of
        the WovenUI Ember kit for the app shell: a sidebar that collapses to an icon rail and opens as a drawer on small
        screens, and a topbar with a hamburger toggle, brand, actions and user
        block. Both render the CSS kit markup (wu-sidebar, wu-topbar); the frame
        below is a live shell, and the buttons under it drive its sidebar.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Collapsed icon rail: each wu-sidebar-label shows as a tooltip on hover or focus.</span></li>
        <li><span>Mobile drawer dialog: focus trap, Esc and backdrop close.</span></li>
        <li><span>Sections with headings, link lists and nested group lists; router links and button links share wu-sidebar-link.</span></li>
        <li><span>Topbar with toggle, brand, search, end group and user slots.</span></li>
      </ul>
    </Section>

    <Section @title="Sidebar" @id="sidebar">
      <h3 class="woven-subtitle">Brand, links and footer</h3>
      <p class="woven-note">brandTitle and brandSubtitle render the wu-sidebar-header; the default block holds wu-sidebar-section groups with a wu-sidebar-heading and a wu-sidebar-list. Router links are LinkTo elements with the wu-sidebar-link class and aria-current="page" on the current one; this frame uses Woven::SidebarLink buttons instead. The footer block is pinned to the bottom of the sidebar, for a version, a plan badge or a sign-out.</p>
      <ul>
        <li><span>collapsed reduces the sidebar to icons. Each wu-sidebar-label is visually hidden and shows as a tooltip on hover or focus. Use it on dense screens where the content needs the width.</span></li>
        <li><span>With dismissible, below the md breakpoint the sidebar renders in a wu-drawer dialog: open shows it, Escape and the backdrop call onDismiss, and the topbar's hamburger toggles it. Narrow the window, then press Toggle mobile sidebar.</span></li>
      </ul>
      <Example @layout="block" @example="shell/frame" />

      <Example
        @title="Brand block"
        @note="The brand block replaces the title and subtitle with your own markup, for a logo. Named blocks are all-or-nothing: with a brand or footer block the navigation goes in an explicit default block."
        @layout="block"
        @example="shell/brand"
      />

      <h3 class="woven-subtitle">Sidebar arguments</h3>
      <Table @kind="args" @component="Woven::Sidebar" />
      <h3 class="woven-subtitle">Sidebar callbacks</h3>
      <Table @kind="callbacks" @component="Woven::Sidebar" />
      <h3 class="woven-subtitle">Sidebar blocks</h3>
      <Table @kind="blocks" @component="Woven::Sidebar" />
    </Section>

    <Section @title="Sidebar link" @id="sidebar-link">
      <p class="woven-note">A button form of wu-sidebar-link for an action rather than a route transition, with an icon, a label and an active flag (aria-current). For routes use LinkTo with class wu-sidebar-link so the URL and middle-click work. Nesting is structural: put links in a wu-sidebar-list inside a wu-sidebar-group, a details element with a wu-sidebar-toggle summary, which indents them. A block replaces the label, for a count badge beside the text.</p>
      <Example @layout="block" @example="shell/links" />

      <h3 class="woven-subtitle">Sidebar link arguments</h3>
      <Table @kind="args" @component="Woven::SidebarLink" />
      <h3 class="woven-subtitle">Sidebar link callbacks</h3>
      <Table @kind="callbacks" @component="Woven::SidebarLink" />
      <h3 class="woven-subtitle">Sidebar link blocks</h3>
      <Table @kind="blocks" @component="Woven::SidebarLink" />
    </Section>

    <Section @title="Topbar" @id="topbar">
      <Example
        @title="Toggle, brand block, actions, user"
        @note="Inline, non-pinned instance. The hamburger renders only because onToggle is passed and shows below md only; userName and userRole render the trailing user block."
        @layout="block"
        @example="shell/topbar"
      />

      <Example
        @title="Brand argument"
        @note="brand renders plain text when no brand block is given. Without onToggle there is no hamburger."
        @layout="block"
        @example="shell/brand-arg"
      />

      <Example
        @title="Search slot"
        @note="The search block renders between the brand and the end group, unwrapped."
        @layout="block"
        @example="shell/search"
      />

      <Example
        @title="User block"
        @note="The user block replaces the name and role text with custom markup such as an avatar."
        @layout="block"
        @example="shell/user-block"
      />

      <Example
        @title="Sticky"
        @note="sticky adds the kit pinned modifier: the bar sticks to the top of its scroll container with a shadow once stuck. In an app shell the bar stays in view while the page scrolls."
        @layout="block"
        @example="shell/sticky-bar"
      />

      <h3 class="woven-subtitle">Topbar arguments</h3>
      <Table @kind="args" @component="Woven::Topbar" />
      <h3 class="woven-subtitle">Topbar callbacks</h3>
      <Table @kind="callbacks" @component="Woven::Topbar" />
      <h3 class="woven-subtitle">Topbar blocks</h3>
      <Table @kind="blocks" @component="Woven::Topbar" />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The sidebar renders a nav labeled by @label (default "Main"); the topbar renders a header. The toggle is a button labeled "Toggle navigation".</span></li>
        <li><span>Mark the current link with aria-current="page". In the collapsed rail the label stays in the accessibility tree and shows as a tooltip on hover and focus.</span></li>
        <li><span>SidebarLink is a native button; LinkTo links are anchors with hrefs, so middle-click and copy-link work.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>The sidebar is a flex sibling at the inline start, so the whole shell mirrors under dir="rtl". The mobile drawer docks to the inline start.</span></li>
        <li><span>Rail tooltips and the group chevron are inline-logical and mirror under dir="rtl".</span></li>
      </ul>
    </Section>
  </Page>
</template>
