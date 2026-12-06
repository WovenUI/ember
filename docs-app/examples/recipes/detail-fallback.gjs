import DetailPage from '@wovenui/ember/components/detail-page';
import Text from '@wovenui/ember/components/text';

const crumbs = [{ label: 'Page recipes', route: 'woven.recipes' }];

<template>
  <DetailPage @crumbs={{crumbs}} @title={{null}} @titleFallback="Unnamed contact">
    <:body>
      <Text @size="sm" @muted={{true}} @text="The record has no name." />
    </:body>
  </DetailPage>
</template>
