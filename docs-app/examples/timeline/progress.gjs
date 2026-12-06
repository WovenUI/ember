import Timeline from '@wovenui/ember/components/timeline';
import TimelineItem from '@wovenui/ember/components/timeline-item';

<template>
  <Timeline>
    <TimelineItem @title="Offer accepted (completed)" @timestamp="Mon" />
    <TimelineItem
      @title="Site visit"
      @timestamp="Thu"
      @active={{true}}
      @description="Scheduled for Thursday."
    />
    <TimelineItem @title="Lease signed" />
  </Timeline>
</template>
