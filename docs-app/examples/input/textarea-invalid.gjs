import Textarea from '@wovenui/ember/components/textarea';

<template>
  <Textarea
    @invalid={{true}}
    @value="Too long for this field"
    @rows={{2}}
    aria-label="Listing summary"
  />
</template>
