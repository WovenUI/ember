import { LinkTo } from '@ember/routing';
import { htmlSafe } from '@ember/template';
import { pageTitle } from 'ember-page-title';
import Text from '@wovenui/ember/components/text';
import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import { NAV_SECTIONS } from '../nav.js';
import support from '../generated/support.json';
import hostsListing from '../examples/index/application.gjs?highlight';

const HOSTS_LISTING = htmlSafe(hostsListing);

const PACKAGES = [
  {
    name: '@wovenui/core',
    path: '@wovenui/core',
    role: 'Tokens, color scales, utility classes and the element baseline. Your app configures it once.',
  },
  {
    name: '@wovenui/components',
    path: '@wovenui/components',
    role: 'The CSS kit: wu-* blocks with bare compound modifiers (wu-btn brand sm) and state in ARIA attributes, in @layer components. The Ember styles load it as one bundle; its optional script is not loaded.',
  },
  {
    name: '@wovenui/ember',
    path: '@wovenui/ember/components/<name>',
    role: 'Glimmer components that render the CSS kit markup, plus the hosts, services and modifiers behind them and the parts the CSS kit lacks (layer, tooltip, data table).',
  },
];

<template>
  {{pageTitle "Ember kit overview"}}
  <Page
    @id="index"
    @title="WovenUI Ember kit"
    @subtitle="Glimmer components over the WovenUI SCSS component layer."
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        The WovenUI Ember kit is a set of Glimmer components for Ember apps
        that render the WovenUI CSS kit and own its state. It is one
        vocabulary in three packages: core tokens and utilities, the CSS kit,
        and the Ember components. Every component whitelists its variants,
        falls back to the default on a typo, spreads
        <code class="wu-code">...attributes</code>
        last on its root, and carries
        <code class="wu-code">data-test-*</code>
        hooks for tests.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Glimmer components over one CSS kit vocabulary, each documented with every variant live.</span></li>
        <li><span>One core configuration reskins the kit in light and dark; component variables tune one instance.</span></li>
        <li><span>Right to left at both layers, verified with the RTL switch on every page.</span></li>
        <li><span>Four hosts and their services handle everything that floats.</span></li>
      </ul>
    </Section>

    <Section @title="Packages" @id="packages">
      <div class="wu-table-scroll woven-doc__table" tabindex="0" role="region" aria-label="Packages">
        <table class="wu-table sm">
          <thead>
            <tr>
              <th scope="col">Package</th>
              <th scope="col">Import path</th>
              <th scope="col">Role</th>
            </tr>
          </thead>
          <tbody>
            {{#each PACKAGES as |pkg|}}
              <tr>
                <td><code class="wu-code">{{pkg.name}}</code></td>
                <td><code class="wu-code">{{pkg.path}}</code></td>
                <td>{{pkg.role}}</td>
              </tr>
            {{/each}}
          </tbody>
        </table>
      </div>
    </Section>

    <Section @title="Install" @id="install">
      <Text @text="Tested on Ember {{support.emberTested}}: the full test suite runs on each of these versions in CI." />
      <Example
        @title="Styles"
        @note="Configure core first, with utility classes on and the core tooltips off, because the kit markup uses core utility classes and Woven::TooltipHost draws the tooltips. Then load the Ember styles once, in the global stylesheet, and import that stylesheet from app/app.js: import './styles/app.scss';"
        @layout="block"
        @example="index/styles"
      >
        <Text
          @size="sm"
          @muted={{true}}
          @text="Both compile into one stylesheet through Vite; no runtime CSS is injected."
        />
      </Example>

      <div class="woven-example">
        <h3 class="woven-subtitle">Mount the hosts</h3>
        <p class="woven-note">Four hosts render once in the application template, after the routed content and in this order. Menus, popovers and tooltips render into the body layer, or into the layer of the open dialog that contains their trigger. An app with an application.hbs template writes the same hosts without imports, as &lt;Woven::ToastRegion /&gt; and so on, after the outlet.</p>
        <div class="woven-example__preview m-block has-code">
          <ul>
            <li><span>Modals and drawers are native dialogs in the browser top layer; each carries its own wu-layer, because a modal dialog makes the body layer inert.</span></li>
            <li><span>LayerHost before TooltipHost, so a tooltip on a menu item paints above the menu.</span></li>
            <li><span>Toasts sit one z-index level higher, above everything.</span></li>
          </ul>
        </div>
        {{HOSTS_LISTING}}
      </div>
    </Section>

    <Section @title="Theming" @id="theming">
      <p class="woven-note">The kit owns no colors: every color is a core token. Set the brand in the core configuration and core builds its whole scale and every brand state (fill, hover, active, subtle, border, text and text on the fill) for light and dark. Overriding --wu-brand at runtime changes only the fill, and in OS dark mode core's dark fallback still wins. A data-theme attribute themes one subtree; component variables such as --wu-modal--Width tune one instance.</p>
      <Example @layout="block" @example="index/theming">
        <Text
          @size="sm"
          @muted={{true}}
          @text="The theme toggle in the header sets data-theme on the html element. Try it: every surface, text and border token on this site follows."
        />
      </Example>
    </Section>

    <Section @title="Right to left" @id="rtl">
      <Example
        @note="The kit runs under a dir attribute on the html element with no per-use changes. The SCSS layer is right to left on its own (logical properties, mirrored keyframes); the components add reading-direction arrow keys, LTR pinning for numeric inputs and mirrored directional icons."
        @layout="block"
        @example="index/rtl"
      >
        <Text
          @size="sm"
          @muted={{true}}
          @text="The RTL switch in the header flips the whole site. Each component page lists its direction-specific behavior under RTL."
        />
      </Example>
    </Section>

    <Section @title="Pages" @id="pages">
      {{#each NAV_SECTIONS as |group|}}
        <h3 class="woven-subtitle">{{group.label}}</h3>
        <nav class="woven-toc" aria-label={{group.label}}>
          {{#each group.items as |entry|}}
            <LinkTo
              @route={{entry.route}}
              class="woven-toc__link"
              data-test-woven-toc={{entry.route}}
            >
              {{entry.label}}
            </LinkTo>
          {{/each}}
        </nav>
      {{/each}}
    </Section>
  </Page>
</template>
