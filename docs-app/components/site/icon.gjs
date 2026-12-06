import { get } from '@ember/helper';
import { icons } from '../../../../../landing/src/components/landing/icons';

// One icon of the main site's set (landing/src/components/landing/icons.ts), drawn as SiteHeader.astro draws it.
<template>
  <svg class="site-icon" viewBox="0 0 256 256" width="1em" height="1em" aria-hidden="true" ...attributes>
    <path d={{get icons @name}} fill="currentColor" />
  </svg>
</template>
