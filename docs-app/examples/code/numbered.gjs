const LINES = [
  'import Component from "@glimmer/component";',
  '',
  'export default class Example extends Component {}',
];

<template>
  <div class="wu-code-block m-numbered">
    <pre class="wu-code-block__content">{{#each LINES as |line|}}<span class="wu-code-block__line">{{line}}</span>{{/each}}</pre>
  </div>
</template>
