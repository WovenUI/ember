import List from '@wovenui/ember/components/list';
import Tag from '@wovenui/ember/components/tag';

<template>
  <List class="divided">
    <li class="wu-list-item">
      <div class="wu-list-body">
        <p class="wu-list-title">March rent</p>
        <p class="wu-list-text">Unit 1204, $8,500</p>
      </div>
      <Tag @variant="success" @text="Paid" />
    </li>
    <li class="wu-list-item">
      <div class="wu-list-body">
        <p class="wu-list-title">April rent</p>
        <p class="wu-list-text">Unit 1204, $8,500</p>
      </div>
      <Tag @variant="warning" @text="Due" />
    </li>
  </List>
</template>
