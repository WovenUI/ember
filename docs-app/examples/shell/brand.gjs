import Sidebar from '@wovenui/ember/components/sidebar';
import SidebarLink from '@wovenui/ember/components/sidebar-link';

<template>
  <div class="woven-shell-demo">
    <Sidebar @label="Brand block demo">
      <:brand>
        <svg width="36" height="36" viewBox="0 0 36 36" role="img" aria-label="Acme logo">
          <rect width="36" height="36" rx="8" fill="currentColor" />
        </svg>
        <span class="wu-title sm">Acme</span>
      </:brand>
      <:default>
        <ul class="wu-sidebar-list">
          <li><SidebarLink @icon="▤" @label="Units" @active={{true}} /></li>
        </ul>
      </:default>
    </Sidebar>
  </div>
</template>
