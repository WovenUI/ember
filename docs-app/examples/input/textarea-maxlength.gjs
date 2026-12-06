import Textarea from '@wovenui/ember/components/textarea';

<template>
  <Textarea
    @maxlength={{80}}
    @rows={{2}}
    @placeholder="Max 80 characters"
    aria-label="Short note"
  />
</template>
