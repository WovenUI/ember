import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import Table from '../components/woven-docs/table.js';
import { pageTitle } from 'ember-page-title';

const CLASSES = [
  { name: 'wu-check-group', description: 'Lays out a run of checkboxes or radios with consistent row and column gaps.' },
];

<template>
  {{pageTitle "Ember Checkbox, Radio and Toggle components"}}
  <Page
    @id="checkbox"
    @title="Checkbox, Radio, Toggle"
    @subtitle="Boolean and single-choice controls built on native inputs."
    @components="Woven::Checkbox, Woven::Radio, Woven::Toggle"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::Checkbox</code>,
        <code class="wu-code">Woven::Radio</code> and
        <code class="wu-code">Woven::Toggle</code> are the Ember components for
        boolean and single-choice controls. Each control is a label element wrapping a native input, so clicking
        the text toggles the control and screen readers read the label
        without extra wiring. They render the CSS kit
        <code class="wu-code">wu-checkbox</code>,
        <code class="wu-code">wu-radio</code>
        and
        <code class="wu-code">wu-toggle</code>
        (a checkbox with role switch). Use a checkbox for a choice that is saved with
        the form, a toggle for a setting that applies at once, and radios for
        one pick out of a few. Radios are individual components; the caller
        owns the group value and derives each
        <code class="wu-code">@checked</code>
        from it.
      </p>
    </Section>

    <Section @title="Features" @id="features">
      <ul>
        <li><span>Native inputs inside labels; disabled sets the real attribute.</span></li>
        <li><span>Checkbox indeterminate state synced to the DOM property.</span></li>
        <li><span>Radio reports its own value only when it becomes checked.</span></li>
        <li><span>Three kit sizes on all three controls (sm, default, lg); xs renders sm.</span></li>
        <li><span>Toggle with a brand track and a trailing label; the kit has no track colors or in-track text.</span></li>
        <li><span>The kit wu-check-group class lays out a run of controls.</span></li>
      </ul>
    </Section>

    <Section @title="Checkbox" @id="checkbox-examples">
      <Example
        @title="Controlled"
        @note="The onChange callback reports the new boolean; store it and pass it back as checked. The label text is the click target."
        @example="checkbox/controlled"
      />

      <Example
        @title="Indeterminate"
        @note="The mixed state of a parent whose children are partly selected, such as a select-all header. It is a DOM property, synced on insert and on change."
        @example="checkbox/indeterminate"
      />

      <Example
        @title="Disabled"
        @note="Checked, a choice that is on and cannot be changed here, such as a permission inherited from a role; unchecked, a choice that is off and not available on the current plan."
        @example="checkbox/disabled"
      />

      <Example
        @title="Without a visible label"
        @note="In a table cell the row is the label; pass aria-label, which the component moves to the native input, so the control still has a name."
        @example="checkbox/unlabeled"
      />

      <Example
        @title="Sizes"
        @note="Kit sm, default and lg scale the font and so the box; xs renders sm. Pick the step that matches the inputs and buttons in the same row."
        @example="checkbox/sizes"
      />

      <Example
        @title="Group layout"
        @note="The kit wu-check-group class spaces a run of controls and wraps them on narrow screens. Use it for any set of checkboxes or radios."
        @layout="block"
        @example="checkbox/group"
      />

      <h3 class="woven-subtitle">Checkbox arguments</h3>
      <Table @kind="args" @component="Woven::Checkbox" />
      <h3 class="woven-subtitle">Checkbox callbacks</h3>
      <Table @kind="callbacks" @component="Woven::Checkbox" />
    </Section>

    <Section @title="Radio" @id="radio">
      <Example
        @title="Group with a shared name"
        @note="Each radio derives checked from the group value and reports its own value when chosen. The shared name makes arrow keys move between them natively."
        @layout="block"
        @example="checkbox/radio-group"
      />

      <Example
        @title="Disabled"
        @note="An option that exists but is not available, kept visible so the user knows it is there."
        @example="checkbox/radio-disabled"
      />

      <Example
        @title="Sizes"
        @note="The same three steps as Checkbox, so a radio set lines up with checkboxes of the same size."
        @example="checkbox/radio-sizes"
      />

      <Example
        @title="Block label"
        @note="A block replaces the label text, for a title with a muted description beside it."
        @example="checkbox/radio-block"
      />

      <h3 class="woven-subtitle">Radio arguments</h3>
      <Table @kind="args" @component="Woven::Radio" />
      <h3 class="woven-subtitle">Radio callbacks</h3>
      <Table @kind="callbacks" @component="Woven::Radio" />
    </Section>

    <Section @title="Toggle" @id="toggle">
      <Example
        @title="Controlled"
        @note="A switch for a setting that applies as soon as it flips. onChange reports the new boolean."
        @example="checkbox/toggle"
      />

      <Example
        @title="Sizes"
        @note="Kit sm for settings lists and table cells, the default, and lg for a single prominent setting; xs renders sm."
        @example="checkbox/toggle-sizes"
      />

      <Example
        @title="Disabled"
        @note="Shows the current state without allowing a change, for settings locked by plan or role."
        @example="checkbox/toggle-disabled"
      />

      <Example
        @title="Trailing label"
        @note="A block renders the label beside the track inside the label element, so it is the accessible name and the click target."
        @example="checkbox/toggle-label"
      />
    </Section>

    <Section @title="Toggle reference" @id="toggle-variants">
      <h3 class="woven-subtitle">Toggle arguments</h3>
      <Table @kind="args" @component="Woven::Toggle" />
      <h3 class="woven-subtitle">Toggle callbacks</h3>
      <Table @kind="callbacks" @component="Woven::Toggle" />
      <h3 class="woven-subtitle">Toggle blocks</h3>
      <Table @kind="blocks" @component="Woven::Toggle" />
    </Section>

    <Section @title="Raw classes" @id="classes">
      <Table @kind="classes" @rows={{CLASSES}} />
    </Section>

    <Section @title="Accessibility" @id="accessibility">
      <ul>
        <li><span>The input sits inside its label, so the label text is the accessible name and the click target.</span></li>
        <li><span>A toggle without a block, or a checkbox without a label, has no visible name; pass aria-label or aria-labelledby, which the component moves from the label element to the native input, or wrap it in Woven::Field.</span></li>
        <li><span>Radios in one set share @name so arrow keys move between them natively.</span></li>
      </ul>
    </Section>

    <Section @title="RTL" @id="rtl">
      <ul>
        <li><span>Label spacing uses inline gaps, so the control sits on the leading side in both directions.</span></li>
        <li><span>The kit moves the toggle thumb toward the inline end when on, so it travels to the left under dir="rtl".</span></li>
      </ul>
    </Section>
  </Page>
</template>
