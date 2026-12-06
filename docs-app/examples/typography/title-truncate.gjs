import Title from '@wovenui/ember/components/title';

<template>
  <Title
    @size="sm"
    @tag="h4"
    @truncate={{true}}
    @text="A very long unit description that should truncate with an ellipsis when the container is narrow"
  />
</template>
