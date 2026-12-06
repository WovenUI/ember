const LINES = Array.from({ length: 30 }, (_, index) => `line ${index + 1}`);

<template>
  <div class="wu-code-block m-scrollable">
    <pre class="wu-code-block__content">{{#each LINES as |line|}}{{line}}
{{/each}}</pre>
  </div>
</template>
