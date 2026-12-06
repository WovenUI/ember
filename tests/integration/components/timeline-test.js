import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TIMELINE = '[data-test-wu-timeline]';
const ITEM = '[data-test-wu-timeline-item]';
const TITLE = '[data-test-wu-timeline-title]';
const TIME = '[data-test-wu-timeline-timestamp]';
const DESCRIPTION = '[data-test-wu-timeline-description]';
const META = '[data-test-wu-timeline-meta]';

module('Integration | Component | woven/timeline', function (hooks) {
  setupRenderingTest(hooks);

  test('renders an ordered list with the kit timeline class', async function (assert) {
    await render(hbs`<Woven::Timeline />`);

    assert.strictEqual(this.element.querySelector(TIMELINE).tagName, 'OL');
    assert.dom(TIMELINE).hasAttribute('class', 'wu-timeline');
  });

  test('the default block renders the items', async function (assert) {
    await render(hbs`
      <Woven::Timeline>
        <Woven::TimelineItem @title="Created" />
        <Woven::TimelineItem @title="Paid" />
      </Woven::Timeline>
    `);

    assert.dom(`${TIMELINE} > li${ITEM}`).exists({ count: 2 });
  });

  test('...attributes land on the list', async function (assert) {
    await render(hbs`<Woven::Timeline class="extra" data-test-x />`);

    assert.dom(TIMELINE).hasClass('extra');
    assert.dom(TIMELINE).hasClass('wu-timeline');
    assert.dom(TIMELINE).hasAttribute('data-test-x');
  });
});

module('Integration | Component | woven/timeline-item', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a list item with the kit item class', async function (assert) {
    await render(hbs`<Woven::TimelineItem />`);

    assert.strictEqual(this.element.querySelector(ITEM).tagName, 'LI');
    assert.dom(ITEM).hasAttribute('class', 'wu-timeline-item');
  });

  test('kit variants add their modifier', async function (assert) {
    for (const variant of ['brand', 'success', 'warning', 'danger', 'info']) {
      this.set('variant', variant);
      await render(hbs`<Woven::TimelineItem @variant={{this.variant}} />`);
      assert.dom(ITEM).hasAttribute('class', `wu-timeline-item ${variant}`, `${variant} renders ${variant}`);
    }
  });

  test('secondary and unknown variants render the default item', async function (assert) {
    for (const variant of ['secondary', 'complete', 'primary']) {
      this.set('variant', variant);
      await render(hbs`<Woven::TimelineItem @variant={{this.variant}} />`);
      assert.dom(ITEM).hasAttribute('class', 'wu-timeline-item', `${variant} renders the default`);
    }
  });

  test('@active sets aria-current step, both ways', async function (assert) {
    await render(hbs`<Woven::TimelineItem @active={{true}} />`);
    assert.dom(ITEM).hasAttribute('aria-current', 'step');

    await render(hbs`<Woven::TimelineItem @active={{false}} />`);
    assert.dom(ITEM).doesNotHaveAttribute('aria-current');
  });

  test('@title renders the kit title part', async function (assert) {
    await render(hbs`<Woven::TimelineItem @title="Created" />`);

    assert.strictEqual(this.element.querySelector(TITLE).tagName, 'P');
    assert.dom(TITLE).hasClass('wu-timeline-title');
    assert.dom(TITLE).hasText('Created');
  });

  test('no title part without @title or an icon block', async function (assert) {
    await render(hbs`<Woven::TimelineItem @timestamp="09:14" />`);

    assert.dom(TITLE).doesNotExist();
  });

  test('the icon block renders a hidden icon inside the title', async function (assert) {
    await render(hbs`
      <Woven::TimelineItem @title="Paid">
        <:icon><b data-test-own-icon>$</b></:icon>
      </Woven::TimelineItem>
    `);

    assert.dom(`${TITLE} span[aria-hidden="true"] [data-test-own-icon]`).exists();
    assert.dom(TITLE).hasText('$ Paid');
  });

  test('the icon block alone still renders the title part', async function (assert) {
    await render(hbs`
      <Woven::TimelineItem>
        <:icon><b data-test-own-icon>$</b></:icon>
      </Woven::TimelineItem>
    `);

    assert.dom(`${TITLE} [data-test-own-icon]`).exists();
  });

  test('without the icon block the title has no icon span', async function (assert) {
    await render(hbs`<Woven::TimelineItem @title="Paid" />`);

    assert.dom(`${TITLE} span`).doesNotExist();
  });

  test('@timestamp renders the kit time part, absent without it', async function (assert) {
    await render(hbs`<Woven::TimelineItem @timestamp="09:14" />`);
    assert.dom(TIME).hasClass('wu-timeline-time');
    assert.dom(TIME).hasText('09:14');

    await render(hbs`<Woven::TimelineItem />`);
    assert.dom(TIME).doesNotExist();
  });

  test('@description renders the kit text part, absent without it', async function (assert) {
    await render(hbs`<Woven::TimelineItem @description="Invoice sent" />`);
    assert.strictEqual(this.element.querySelector(DESCRIPTION).tagName, 'P');
    assert.dom(DESCRIPTION).hasClass('wu-timeline-text');
    assert.dom(DESCRIPTION).hasText('Invoice sent');

    await render(hbs`<Woven::TimelineItem />`);
    assert.dom(DESCRIPTION).doesNotExist();
  });

  test('the default block replaces @description', async function (assert) {
    await render(hbs`
      <Woven::TimelineItem @description="Ignored">
        <div data-test-own-body>Custom body</div>
      </Woven::TimelineItem>
    `);

    assert.dom(`${ITEM} [data-test-own-body]`).hasText('Custom body');
    assert.dom(DESCRIPTION).doesNotExist();
    assert.dom(ITEM).doesNotIncludeText('Ignored');
  });

  test('@meta renders a second time part, absent without it', async function (assert) {
    await render(hbs`<Woven::TimelineItem @meta="by Ada" />`);
    assert.dom(META).hasClass('wu-timeline-time');
    assert.dom(META).hasText('by Ada');

    await render(hbs`<Woven::TimelineItem />`);
    assert.dom(META).doesNotExist();
  });

  test('parts render in order: title, time, description, meta', async function (assert) {
    await render(
      hbs`<Woven::TimelineItem @title="T" @timestamp="S" @description="D" @meta="M" />`,
    );

    const order = Array.from(this.element.querySelector(ITEM).children).map(
      (child) => child.textContent.trim(),
    );
    assert.deepEqual(order, ['T', 'S', 'D', 'M']);
  });

  test('...attributes land on the list item', async function (assert) {
    await render(hbs`<Woven::TimelineItem class="extra" data-test-x />`);

    assert.dom(ITEM).hasClass('extra');
    assert.dom(ITEM).hasClass('wu-timeline-item');
    assert.dom(ITEM).hasAttribute('data-test-x');
  });
});
