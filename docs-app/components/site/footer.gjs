import { version } from '../../../package.json';
import logo from '../../../../../landing/src/assets/logo.svg';
import { footerLinks } from '../../../../../landing/src/components/site/footer-links';
import Icon from './icon.gjs';

// The main site's footer (landing/src/components/site/SiteFooter.astro) with its class names, plus the Ember links.
const { learn: LEARN, source: SOURCE } = footerLinks('Ember');

const year = new Date().getFullYear();

<template>
  <footer class="site-footer">
    <div class="site-container site-footer__inner">
      <div>
        <a class="site-wordmark flex x-center gap-2" href="/">
          <img src={{logo}} alt="WovenUI Logo" width="28" height="28" />
          WovenUI
        </a>
        <p class="site-footer__line">The SCSS foundation for design systems. Readable classes, tokens for every theme, plain CSS out.</p>
      </div>
      <nav class="site-footer__nav" aria-label="Footer">
        <div>
          <h2 class="site-footer__title">Learn</h2>
          <ul class="site-footer__list">
            {{#each LEARN as |link|}}
              <li><a class="site-footer__link" href={{link.href}} aria-current={{link.current}}>{{link.label}}</a></li>
            {{/each}}
          </ul>
        </div>
        <div>
          <h2 class="site-footer__title">Source</h2>
          <ul class="site-footer__list">
            {{#each SOURCE as |link|}}
              <li><a class="site-footer__link" href={{link.href}}><Icon @name={{link.icon}} />{{link.label}}</a></li>
            {{/each}}
          </ul>
        </div>
      </nav>
    </div>
    <div class="site-container">
      <div class="site-footer__legal">
        <span>Ember {{version}}</span>
        <span>MIT license</span>
        <span><a href="/privacy/">Privacy</a></span>
        <span>&copy; {{year}} <a href="https://aalasolutions.com">AALA IT Solutions</a></span>
      </div>
    </div>
  </footer>
</template>
