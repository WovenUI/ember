import PageHeader from '@wovenui/ember/components/page-header';
import Breadcrumb from '@wovenui/ember/components/breadcrumb';

const crumbs = [{ label: 'Properties', route: 'woven.recipes' }];

<template>
  <PageHeader @title="Riverside Tower">
    <:breadcrumb>
      <Breadcrumb @items={{crumbs}} @compact={{true}} @parentsOnly={{true}} />
    </:breadcrumb>
  </PageHeader>
</template>
