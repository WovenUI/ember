import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import logo from '../../../../../landing/src/assets/logo.svg';
import { kits } from '../../../../../landing/src/components/site/kits';
import Icon from './icon.gjs';

// The main site's header (landing/src/components/site/SiteHeader.astro) with its class names, so _site.scss styles it.
// The theme toggle shares the site's storage key; the direction switch is the docs' own.
const SECTIONS = [
  { href: '/core/', label: 'Docs' },
  { href: '/playground/', label: 'Playground' },
  { href: '/vs/', label: 'Comparisons' },
  { href: '/components/', label: 'UI components', current: 'page', kits: true },
  { href: '/guides/', label: 'Guides' },
];

// This docs site's kit: marked in the menu and named after the wordmark
const KIT_HREF = '/ember/';
const KITS = kits.map((kit) => ({ ...kit, current: kit.href === KIT_HREF ? 'page' : undefined }));

const root = document.documentElement;
const media = matchMedia('(prefers-color-scheme: dark)');
const currentTheme = () => root.dataset.theme || (media.matches ? 'dark' : 'light');

export default class SiteHeader extends Component {
  @service router;

  sections = SECTIONS;
  kits = KITS;
  kit = KITS.find((kit) => kit.current);
  logo = logo;

  @tracked theme = currentTheme();
  @tracked dir = root.dir || 'ltr';

  constructor() {
    super(...arguments);
    media.addEventListener('change', this.followSystem);
  }

  willDestroy() {
    super.willDestroy(...arguments);
    media.removeEventListener('change', this.followSystem);
  }

  get themeLabel() {
    return `Switch to ${this.theme === 'dark' ? 'light' : 'dark'} theme`;
  }

  // The docs header spans the window, as the Starlight header of the wovenui.com docs does.
  get inDocs() {
    return (this.router.currentRouteName ?? '').startsWith('woven');
  }

  get isRtl() {
    return this.dir === 'rtl';
  }

  get dirLabel() {
    return this.isRtl ? 'Switch to left to right' : 'Switch to right to left';
  }

  @action
  followSystem() {
    let stored = null;
    try {
      stored = localStorage.getItem('starlight-theme');
    } catch {
      // Storage blocked: follow the system only.
    }
    if (stored !== 'light' && stored !== 'dark') root.dataset.theme = media.matches ? 'dark' : 'light';
    this.theme = currentTheme();
  }

  @action
  toggleTheme() {
    const next = currentTheme() === 'dark' ? 'light' : 'dark';
    root.dataset.theme = next;
    try {
      localStorage.setItem('starlight-theme', next);
    } catch {
      // Storage blocked: the choice lasts for this page only.
    }
    this.theme = next;
  }

  @action
  toggleDir() {
    this.dir = this.isRtl ? 'ltr' : 'rtl';
    root.dir = this.dir;
  }

  <template>
    <header class="site-header {{if this.inDocs 'site-header--docs'}}">
      <div class="site-container site-header__inner">
        <a class="site-wordmark flex x-center gap-2" href="/">
          <img src={{this.logo}} alt="WovenUI Logo" width="28" height="28" />
          <span class="site-wordmark__text">WovenUI <span class="site-wordmark__suffix">{{this.kit.label}}</span></span>
        </a>
        <nav class="site-nav" aria-label="Main">
          {{#each this.sections as |item|}}
            {{#if item.kits}}
              <button class="site-nav__link site-nav__section site-nav__kits" type="button" popovertarget="site-kits" aria-current={{item.current}}>
                {{item.label}}
                <Icon @name="caret-down" class="site-nav__caret" />
              </button>
              <nav class="wu-dropdown site-kits" id="site-kits" popover aria-label={{item.label}}>
                {{#each this.kits as |kit|}}
                  <a class="wu-dropdown-item site-kits__item" href={{kit.href}} aria-current={{kit.current}}>
                    <span class="site-kits__label">{{kit.label}}</span>
                    <span class="site-kits__description">{{kit.description}}</span>
                  </a>
                {{/each}}
              </nav>
            {{else}}
              <a class="site-nav__link site-nav__section" href={{item.href}} aria-current={{item.current}}>{{item.label}}</a>
            {{/if}}
          {{/each}}
          <a class="wu-btn quiet icon" href="https://github.com/WovenUI/ember" aria-label="GitHub">
            <Icon @name="github-logo" />
          </a>
          <button
            class="wu-btn quiet icon site-dir-toggle"
            type="button"
            aria-label={{this.dirLabel}}
            aria-pressed={{if this.isRtl "true" "false"}}
            data-test-docs-dir
            {{on "click" this.toggleDir}}
          >{{if this.isRtl "LTR" "RTL"}}</button>
          <button
            class="wu-btn quiet icon site-theme-toggle"
            type="button"
            aria-label={{this.themeLabel}}
            data-theme-toggle
            {{on "click" this.toggleTheme}}
          >
            <Icon @name="moon" class="site-theme-toggle__moon" />
            <Icon @name="sun" class="site-theme-toggle__sun" />
          </button>
          <button class="wu-btn quiet icon site-header__menu-button" type="button" aria-label="Menu" popovertarget="site-menu">
            <svg class="site-icon" viewBox="0 0 256 256" width="1em" height="1em" aria-hidden="true">
              <path
                d="M222,128a6,6,0,0,1-6,6H40a6,6,0,0,1,0-12H216A6,6,0,0,1,222,128ZM40,70H216a6,6,0,0,0,0-12H40a6,6,0,0,0,0,12ZM216,186H40a6,6,0,0,0,0,12H216a6,6,0,0,0,0-12Z"
                fill="currentColor"
              />
            </svg>
          </button>
        </nav>
        <nav class="wu-dropdown inline-end site-menu" id="site-menu" popover aria-label="Menu">
          {{#each this.sections as |item|}}
            {{#if item.kits}}
              <div class="site-menu__group" role="group" aria-labelledby="site-menu-kits">
                <span class="site-menu__heading" id="site-menu-kits">{{item.label}}</span>
                {{#each this.kits as |kit|}}
                  <a class="wu-dropdown-item site-kits__item" href={{kit.href}} aria-current={{kit.current}}>
                    <span class="site-kits__label">{{kit.label}}</span>
                    <span class="site-kits__description">{{kit.description}}</span>
                  </a>
                {{/each}}
              </div>
            {{else}}
              <a class="wu-dropdown-item" href={{item.href}} aria-current={{item.current}}>{{item.label}}</a>
            {{/if}}
          {{/each}}
        </nav>
      </div>
    </header>
  </template>
}
