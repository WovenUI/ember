import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { LinkTo } from '@ember/routing';
import { htmlSafe } from '@ember/template';
import { pageTitle } from 'ember-page-title';
import Alert from '@wovenui/ember/components/alert';
import Avatar from '@wovenui/ember/components/avatar';
import Button from '@wovenui/ember/components/button';
import Card from '@wovenui/ember/components/card';
import List from '@wovenui/ember/components/list';
import Progress from '@wovenui/ember/components/progress';
import Segmented from '@wovenui/ember/components/segmented';
import Stat from '@wovenui/ember/components/stat';
import Tag from '@wovenui/ember/components/tag';
import Icon from '../components/site/icon.gjs';
import SiteFooter from '../components/site/footer.gjs';
import { NAV_SECTIONS } from '../nav.js';
import Usage from '../examples/landing/usage.gjs';
import stylesListing from '../examples/index/styles.scss?highlight';
import hostsListing from '../examples/index/application.gjs?highlight';
import usageListing from '../examples/landing/usage.gjs?highlight';
import support from '../generated/support.json';

// Landing page at /ember/, in the structure of the components landing at /components/.
const INSTALL = 'pnpm add @wovenui/ember @wovenui/components @wovenui/core sass-embedded';

export default class LandingPage extends Component {
  groups = NAV_SECTIONS;
  pageCount = NAV_SECTIONS.reduce((sum, group) => sum + group.items.length, 0);
  install = INSTALL;
  stylesListing = htmlSafe(stylesListing);
  hostsListing = htmlSafe(hostsListing);
  usageListing = htmlSafe(usageListing);

  periods = [
    { id: 'monthly', label: 'Monthly' },
    { id: 'yearly', label: 'Yearly' },
  ];

  @tracked period = 'monthly';
  @tracked copied = false;

  @action
  pickPeriod(id) {
    this.period = id;
  }

  @action
  async copyInstall() {
    try {
      await navigator.clipboard.writeText(INSTALL);
      this.copied = true;
      setTimeout(() => (this.copied = false), 2000);
    } catch {
      // Clipboard blocked: the command stays selectable.
    }
  }

  <template>
    {{pageTitle "Ember components on WovenUI core"}}
    <main id="main">
      <section class="kit-hero" aria-labelledby="kit-title">
        <div class="lp-container">
          <h1 class="kit-hero__title" id="kit-title">Ember components on WovenUI core</h1>
          <p class="kit-hero__sub">
            Glimmer components that render the WovenUI CSS kit and own its state. Light, dark and high contrast come from
            core tokens, and every component mirrors in right to left. Tested on Ember {{support.emberTested}}.
          </p>
          <div class="kit-actions">
            <LinkTo @route="woven.index" class="wu-btn brand lg">Read the docs</LinkTo>
            <a class="wu-btn lg" href="#components-title">Browse components</a>
            <span class="lp-cmd lp-cmd--lg">
              <code>{{this.install}}</code>
              <button
                class="wu-btn quiet icon sm round lp-copy"
                type="button"
                aria-label="Copy install command"
                data-copied={{if this.copied ""}}
                {{on "click" this.copyInstall}}
              >
                <Icon @name="copy" class="lp-copy__idle" />
                <Icon @name="check" class="lp-copy__done" />
              </button>
            </span>
          </div>
        </div>

        <div class="kit-wide">
          <div
            class="kit-screen"
            role="region"
            aria-label="Sample team plan built only from WovenUI Ember components. Names and data are fictional."
          >
            <div class="kit-preview">
              <Card>
                <:header>
                  <p class="wu-card-title">Team plan</p>
                  <Tag @variant="success" @text="Active" />
                </:header>
                <:body>
                  <div class="grid cols-2 gap-4 mb-4">
                    <Stat @label="Seats used" @value="8 of 10" />
                    <Stat @variant="success" @label="Projects" @value="24" @delta="+3 this month" />
                  </div>
                  <List class="divided">
                    <li class="wu-list-item">
                      <Avatar @initials="AL" @alt="Ana Lopez" />
                      <div class="wu-list-body">
                        <p class="wu-list-title">Ana Lopez</p>
                        <p class="wu-list-text">ana@example.com</p>
                      </div>
                      <Tag @variant="brand" @text="Owner" />
                    </li>
                    <li class="wu-list-item">
                      <Avatar @initials="BO" @alt="Ben Okafor" />
                      <div class="wu-list-body">
                        <p class="wu-list-title">Ben Okafor</p>
                        <p class="wu-list-text">ben@example.com</p>
                      </div>
                      <Tag @text="Editor" />
                    </li>
                  </List>
                </:body>
                <:footer>
                  <Button @size="sm" @text="Manage seats" data-tooltip="Two seats left on this plan" />
                  <Button @variant="brand" @size="sm" @text="Invite" />
                </:footer>
              </Card>

              <div class="kit-side">
                <Alert @variant="warning" @title="Warning" @description="Two seats left on this plan." />
                <Progress @value={{72}} @showText={{true}} @label="Storage 72%" />
                <Segmented @options={{this.periods}} @value={{this.period}} @onChange={{this.pickPeriod}} aria-label="Billing period" />
              </div>
            </div>
          </div>
        </div>
      </section>

      <section class="kit-section" aria-labelledby="components-title">
        <div class="lp-container">
          <header class="kit-head">
            <h2 class="kit-h2" id="components-title">Browse by need</h2>
            <p class="kit-lead">{{this.pageCount}} pages in {{this.groups.length}} groups. Each page shows every variant live, with the code to copy.</p>
          </header>
          <div class="kit-index">
            {{#each this.groups as |group|}}
              <div>
                <h3 class="guide-group__title">{{group.label}} <span class="kit-index__count">{{group.items.length}}</span></h3>
                <ul class="kit-index__list">
                  {{#each group.items as |item|}}
                    <li><LinkTo @route={{item.route}} class="lp-link">{{item.label}}</LinkTo></li>
                  {{/each}}
                </ul>
              </div>
            {{/each}}
          </div>
        </div>
      </section>

      <section class="kit-section" aria-labelledby="native-title">
        <div class="lp-container">
          <header class="kit-head">
            <h2 class="kit-h2" id="native-title">What you get</h2>
            <p class="kit-lead">The CSS kit draws every component. The Ember layer adds state, keyboard behavior and the parts the kit leaves to an app.</p>
          </header>
          <ul class="kit-native">
            <li>Glimmer components that render the kit markup, with whitelisted variants, <code>...attributes</code> last on the root and <code>data-test-wu-*</code> hooks for tests.</li>
            <li><LinkTo @route="woven.internals">Four hosts and their services</LinkTo> for toasts, menus, tooltips and dialogs, so everything that floats renders above the page.</li>
            <li>Parts the CSS kit does not ship: a <LinkTo @route="woven.tooltip">tooltip host</LinkTo>, a <LinkTo @route="woven.table">data table</LinkTo> and <LinkTo @route="woven.recipes">page recipes</LinkTo>.</li>
            <li>Right to left at both layers: logical properties in the styles, reading-direction arrow keys in the components.</li>
          </ul>
        </div>
      </section>

      <section class="kit-section" aria-labelledby="install-title">
        <div class="lp-container">
          <header class="kit-head">
            <h2 class="kit-h2" id="install-title">Load it after core</h2>
            <p class="kit-lead">Core provides tokens and base styles once. The Ember styles add the kit and the Ember-only parts; import the stylesheet once from app/app.js. The four hosts render once in the application template, and components take arguments for variants.</p>
          </header>
          <div class="kit-pair">
            <div>{{this.stylesListing}}</div>
            <div>{{this.hostsListing}}</div>
            <div>{{this.usageListing}}</div>
            <div class="kit-result" role="group" aria-label="Rendered result">
              <span class="lp-code__label">Result</span>
              <div class="kit-result__demo">
                <Usage />
              </div>
            </div>
          </div>
          <p class="kit-note">
            <LinkTo @route="woven.index" class="lp-link">Install guide<Icon @name="arrow-right" class="lp-link__icon" /></LinkTo>
            <a class="lp-link" href="https://www.npmjs.com/package/@wovenui/ember" rel="noopener">@wovenui/ember on npm<Icon @name="arrow-right" class="lp-link__icon" /></a>
          </p>
        </div>
      </section>

      <section class="kit-section" aria-labelledby="packages-title">
        <div class="lp-container">
          <header class="kit-head">
            <h2 class="kit-h2" id="packages-title">The other packages</h2>
            <p class="kit-lead">The Ember kit sits on two packages you can also use on their own.</p>
          </header>
          <ul class="kit-links">
            <li><a class="lp-link" href="/core/">WovenUI core: tokens, utilities and mixins<Icon @name="arrow-right" class="lp-link__icon" /></a></li>
            <li><a class="lp-link" href="/components/">UI components in plain HTML and CSS<Icon @name="arrow-right" class="lp-link__icon" /></a></li>
            <li><a class="lp-link" href="/playground/">Playground<Icon @name="arrow-right" class="lp-link__icon" /></a></li>
          </ul>
          <p class="kit-closing">
            AI agents can load
            <a class="lp-link" href="/ember/llms-full.txt"><code>/ember/llms-full.txt</code></a>, the full guide to the Ember
            components.
          </p>
        </div>
      </section>
    </main>
    <SiteFooter />
  </template>
}
