import Button from '@wovenui/ember/components/button';

<template>
  <div class="wu-code-block">
    <div class="wu-code-block__header">
      <span>app/router.js</span>
      <div class="wu-code-block__actions">
        <Button @variant="ghost" @size="xs" @text="Copy" />
      </div>
    </div>
    <pre class="wu-code-block__content">this.route('woven', function () {
  this.route('button');
});</pre>
  </div>
</template>
