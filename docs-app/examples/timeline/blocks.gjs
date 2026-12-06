import Icon from '@wovenui/ember/components/icon';
import Tag from '@wovenui/ember/components/tag';
import Timeline from '@wovenui/ember/components/timeline';
import TimelineItem from '@wovenui/ember/components/timeline-item';

<template>
  <Timeline>
    <TimelineItem @title="Payment received" @timestamp="Today">
      <:icon><Icon @icon="check" /></:icon>
      <:default><Tag @variant="success" @text="$8,500" /></:default>
    </TimelineItem>
  </Timeline>
</template>
