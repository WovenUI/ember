import Page from '../components/woven-docs/page.js';
import Section from '../components/woven-docs/section.js';
import Example from '../components/woven-docs/example.js';
import { pageTitle } from 'ember-page-title';
import Alert from '@wovenui/ember/components/alert';
import Text from '@wovenui/ember/components/text';
import CellText from '@wovenui/ember/components/cell/text';
import CellMuted from '@wovenui/ember/components/cell/muted';
import CellLink from '@wovenui/ember/components/cell/link';
import CellPerson from '@wovenui/ember/components/cell/person';
import CellTag from '@wovenui/ember/components/cell/tag';
import CellNumber from '@wovenui/ember/components/cell/number';
import CellEmpty from '@wovenui/ember/components/cell/empty';

<template>
  {{pageTitle "Ember page recipes"}}
  <Page
    @id="recipes"
    @title="Page recipes"
    @subtitle="List and detail page recipes with the declared table cells."
    @components="Woven::ListPage, Woven::DetailPage, Woven::Cell::*"
  >
    <Section @title="Overview" @id="overview">
      <p class="woven-doc__intro">
        <code class="wu-code">Woven::ListPage</code> and
        <code class="wu-code">Woven::DetailPage</code> are the Ember page
        recipes, and <code class="wu-code">Woven::Cell::*</code> the table cells
        they use. A recipe owns the order, spacing and Options slot of a page, so
        pages pass words and blocks instead of composing the parts by hand. A
        table column declares its cell once in the column definitions, so every
        row of that column has one shape.
      </p>
      {{outlet}}
    </Section>

    <Section @title="List page, full" @id="list-page">
      <Example
        @title="Every block"
        @note="Header with one action, switcher Tabs with counts, a toolbar with a Segmented, search and Filters on the left, sort and Options on the right, a table body with declared cells, and the range-only pager. The buttons switch the table rows between states."
        @layout="block"
        @example="recipes/list-page"
      />

      <Example
        @title="Declared columns"
        @note="Each dispatched column names its cell class and static cellArgs. Only the Actions column keeps the block path."
        @layout="block"
        @example="recipes/columns"
      >
        <Text @size="sm" @muted={{true}} @text="The table above is rendered from these definitions." />
      </Example>
    </Section>

    <Section @title="List page, minimal" @id="list-page-minimal">
      <Example
        @title="No switcher, no filters"
        @note="The toolbar row always renders: with no toolbar blocks it holds Options on the right."
        @layout="block"
        @example="recipes/minimal"
      />
    </Section>

    <Section @title="Detail page" @id="detail-page">
      <Example
        @title="Crumbs, meta and actions"
        @note="Parent-only crumbs, never a Back button. Tags go in meta, record actions in actions, cards in the body."
        @layout="block"
        @example="recipes/detail"
      />

      <Example
        @title="Title fallback"
        @note="A record with no name still gets an h1: titleFallback is used when title is empty."
        @layout="block"
        @example="recipes/detail-fallback"
      />
    </Section>

    <Section @title="Cell vocabulary" @id="cells">
      <p class="woven-note">Every cell renders "-" for null, undefined or an empty
        string. Kit cells carry no business words; your own cells format money,
        dates and enum labels.</p>
      <div
        class="wu-table-scroll woven-doc__table"
        tabindex="0"
        role="region"
        aria-label="Cell vocabulary"
      >
        <table class="wu-table sm">
          <thead>
            <tr>
              <th scope="col">Cell</th>
              <th scope="col">Layer</th>
              <th scope="col">Arguments</th>
              <th scope="col">Value</th>
              <th scope="col">Empty</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td><code class="wu-code">Woven::Cell::Text</code></td>
              <td>kit</td>
              <td><code class="wu-code">@value</code></td>
              <td><CellText @value="Unit 101" /></td>
              <td><CellText @value={{null}} /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Muted</code></td>
              <td>kit</td>
              <td><code class="wu-code">@value</code></td>
              <td><CellMuted @value="Secondary note" /></td>
              <td><CellMuted @value="" /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Link</code></td>
              <td>kit</td>
              <td><code class="wu-code">@value @route @model</code>
                (cellArgs
                <code class="wu-code">route modelPath</code>)</td>
              <td><CellLink @value="L-1001" @route="woven.recipes.record" @model="1" /></td>
              <td><CellLink @value={{null}} @route="woven.recipes.record" /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Person</code></td>
              <td>kit</td>
              <td><code class="wu-code">@name @initials</code>
                (or
                <code class="wu-code">@value</code>)</td>
              <td><CellPerson @name="Jane Doe" /></td>
              <td><CellPerson @name={{null}} /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Tag</code></td>
              <td>kit</td>
              <td><code class="wu-code">@label @variant</code>
                (cellArgs
                <code class="wu-code">variant</code>)</td>
              <td><CellTag @label="Residential" @variant="info" /></td>
              <td><CellTag @label={{null}} /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Number</code></td>
              <td>kit</td>
              <td><code class="wu-code">@value @locale</code></td>
              <td><CellNumber @value={{12450}} /></td>
              <td><CellNumber @value={{null}} /></td>
            </tr>
            <tr>
              <td><code class="wu-code">Woven::Cell::Empty</code></td>
              <td>kit</td>
              <td>none</td>
              <td><CellEmpty /></td>
              <td><CellEmpty /></td>
            </tr>
          </tbody>
        </table>
      </div>
    </Section>

    <Section @title="Stacked mode" @id="stacked">
      <Alert
        @variant="info"
        @title="Narrow the window below the sm breakpoint"
        @description="Tables with @stacked turn each row into a card. Dispatched columns print their column name as a label before the value; columns with stackedLabel false (Reference) and block-path columns (Actions) do not. The Actions cell moves to the card's first line through its wu-table-actions wrapper."
      />
    </Section>
  </Page>
</template>
