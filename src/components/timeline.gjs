/**
 * @component Woven::Timeline
 * Lists events in order on a vertical rail.
 *
 * Renders the kit `wu-timeline` as an `ol`; each entry is a `Woven::TimelineItem`. When one item
 * sets `@active`, the list reads as a progress rail: earlier items filled, the active one ringed,
 * later ones hollow.
 *
 * @renders wu-timeline
 * @block default - The `Woven::TimelineItem` entries
 * @attribute ...attributes - Lands on the `wu-timeline` list
 * @example hbs
 *   <Woven::Timeline>
 *     <Woven::TimelineItem @title="Created" @timestamp="09:14" @description="Lead captured from the website form." @meta="by Sara" />
 *     <Woven::TimelineItem @title="Contacted" @timestamp="11:02" @description="First WhatsApp message sent." />
 *   </Woven::Timeline>
 * @example hbs
 *   <Woven::Timeline>
 *     <Woven::TimelineItem @title="Offer accepted" @timestamp="Mon" />
 *     <Woven::TimelineItem @title="Site visit" @timestamp="Thu" @active={{true}} @description="Scheduled for Thursday." />
 *     <Woven::TimelineItem @title="Lease signed" />
 *   </Woven::Timeline>
 * @since 1.0.0
 */
<template>
  <ol class="wu-timeline" data-test-wu-timeline ...attributes>
    {{yield}}
  </ol>
</template>
