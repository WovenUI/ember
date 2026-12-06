import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled, triggerKeyEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const nextFrame = () => new Promise((resolve) => requestAnimationFrame(resolve));

module('Integration | Component | woven/popover', function (hooks) {
  setupRenderingTest(hooks);

  test('renders the CSS kit popover parts on the layer', async function (assert) {
    await render(hbs`
      <Woven::Popover @title="Confirm">
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body>Body text</:body>
        <:footer><button type="button">OK</button></:footer>
      </Woven::Popover>
    `);

    await click('[data-test-open]');
    const panel = document.querySelector('[data-test-wu-popover-content]');
    assert.dom(panel).hasClass('wu-popover').hasAttribute('role', 'dialog');
    assert.ok(panel.closest('.wu-layer'), 'hosted on the layer');
    assert.dom(panel).hasAttribute('popover', 'manual');
    assert.true(
      panel.matches(':popover-open'),
      'shown so kit open styles apply',
    );
    const title = panel.querySelector('[data-test-wu-popover-title]');
    assert.dom(title).hasClass('wu-popover-title');
    assert
      .dom(panel.querySelector('[data-test-wu-popover-footer]'))
      .hasClass('wu-popover-actions');
    assert.strictEqual(panel.getAttribute('aria-labelledby'), title.id);
  });

  test('@placement and @align position the panel against the trigger', async function (assert) {
    const container = document.getElementById('ember-testing');
    const transform = container.style.transform;
    const width = container.style.width;
    container.style.transform = 'none';
    container.style.width = '100%';

    await render(hbs`
      <Woven::Popover @placement="end" class="side">
        <:trigger as |toggle|>
          <button type="button" data-test-side {{on "click" toggle}}>Side</button>
        </:trigger>
        <:body>Beside</:body>
      </Woven::Popover>
    `);
    await click('[data-test-side]');
    let panel = document.querySelector('[data-test-wu-popover-content]');
    let trigger = document.querySelector('[data-test-side]').getBoundingClientRect();
    assert.strictEqual(panel.dataset.placement, 'right', 'end resolves to the right in LTR');
    assert.ok(panel.getBoundingClientRect().left >= trigger.right, 'panel sits after the trigger');

    await render(hbs`
      <div style="padding-inline-start: 400px">
        <Woven::Popover @placement="bottom" @align="end">
          <:trigger as |toggle|>
            <button type="button" data-test-end {{on "click" toggle}}>A wide trigger label</button>
          </:trigger>
          <:body>End</:body>
        </Woven::Popover>
      </div>
    `);
    await click('[data-test-end]');
    panel = document.querySelector('[data-test-wu-popover-content]');
    trigger = document.querySelector('[data-test-end]').getBoundingClientRect();
    assert.ok(
      Math.abs(panel.getBoundingClientRect().right - trigger.right) < 1,
      'end edges meet',
    );

    container.style.transform = transform;
    container.style.width = width;
  });

  test('start with no room on either side moves below and never covers the trigger', async function (assert) {
    const container = document.getElementById('ember-testing');
    const transform = container.style.transform;
    const width = container.style.width;
    container.style.transform = 'none';
    container.style.width = '100%';
    // The outer container's transform would make it the containing block of the fixed trigger.
    const outer = document.getElementById('ember-testing-container');
    const outerTransform = outer.style.transform;
    outer.style.transform = 'none';

    await render(hbs`
      <Woven::Popover @placement="start" style="position: fixed; top: 100px; left: 120px; right: 120px;">
        <:trigger as |toggle|>
          <button type="button" data-test-wide style="inline-size: 100%;" {{on "click" toggle}}>Wide</button>
        </:trigger>
        <:body><div style="inline-size: 200px">Beside</div></:body>
      </Woven::Popover>
    `);
    await click('[data-test-wide]');
    const panel = document.querySelector('[data-test-wu-popover-content]');
    const box = panel.getBoundingClientRect();
    const trigger = document.querySelector('[data-test-wide]').getBoundingClientRect();
    assert.strictEqual(panel.dataset.placement, 'bottom', 'neither inline side fits, so it goes below');
    assert.ok(box.top >= trigger.bottom, 'the panel does not cover the trigger');

    container.style.transform = transform;
    container.style.width = width;
    outer.style.transform = outerTransform;
  });

  test('end with no room on either side or below goes above, and with no room anywhere takes the larger space', async function (assert) {
    const container = document.getElementById('ember-testing');
    const transform = container.style.transform;
    const width = container.style.width;
    container.style.transform = 'none';
    container.style.width = '100%';
    const outer = document.getElementById('ember-testing-container');
    const outerTransform = outer.style.transform;
    outer.style.transform = 'none';

    await render(hbs`
      <Woven::Popover @placement="end" style="position: fixed; bottom: 20px; left: 120px; right: 120px; height: 40px;">
        <:trigger as |toggle|>
          <button type="button" data-test-low style="inline-size: 100%; block-size: 100%;" {{on "click" toggle}}>Low</button>
        </:trigger>
        <:body><div style="inline-size: 200px; block-size: 60px">Beside</div></:body>
      </Woven::Popover>
    `);
    await click('[data-test-low]');
    let panel = document.querySelector('[data-test-wu-popover-content]');
    let trigger = document.querySelector('[data-test-low]').getBoundingClientRect();
    assert.strictEqual(panel.dataset.placement, 'top', 'no room below, so it goes above');
    assert.ok(panel.getBoundingClientRect().bottom <= trigger.top, 'the panel does not cover the trigger');

    await render(hbs`
      <Woven::Popover @placement="end" style="position: fixed; top: 120px; bottom: 100px; left: 120px; right: 120px;">
        <:trigger as |toggle|>
          <button type="button" data-test-tall style="inline-size: 100%; block-size: 100%;" {{on "click" toggle}}>Tall</button>
        </:trigger>
        <:body><div style="inline-size: 200px; block-size: 200px">Beside</div></:body>
      </Woven::Popover>
    `);
    await click('[data-test-tall]');
    panel = document.querySelector('[data-test-wu-popover-content]');
    assert.strictEqual(panel.dataset.placement, 'top', 'nothing fits, so it takes the larger space, above');

    container.style.transform = transform;
    container.style.width = width;
    outer.style.transform = outerTransform;
  });

  test('controlled @open asks @onToggle to open and reports @onClose', async function (assert) {
    const toggles = [];
    let closes = 0;
    this.open = false;
    this.onToggle = (value) => toggles.push(value);
    this.onClose = () => closes++;
    await render(hbs`
      <Woven::Popover @title="Actions" @open={{this.open}} @onToggle={{this.onToggle}} @onClose={{this.onClose}}>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body>Body</:body>
      </Woven::Popover>
    `);

    await click('[data-test-open]');
    assert.deepEqual(toggles, [true], 'the trigger asks to open');
    assert
      .dom('[data-test-wu-popover-content]', document.body)
      .doesNotExist('the caller owns the state');

    this.set('open', true);
    await settled();
    assert.dom('[data-test-wu-popover-content]', document.body).exists();

    await triggerKeyEvent(
      document.querySelector('[data-test-wu-popover-content]'),
      'keydown',
      'Escape',
    );
    assert.strictEqual(closes, 1, 'Escape reports the close');
  });

  test('clicking the trigger again closes it', async function (assert) {
    let closes = 0;
    this.onClose = () => closes++;
    await render(hbs`
      <Woven::Popover @onClose={{this.onClose}}>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body>Body</:body>
      </Woven::Popover>
    `);

    await click('[data-test-open]');
    assert.dom('[data-test-wu-popover-content]', document.body).exists('open');

    await click('[data-test-open]');
    assert
      .dom('[data-test-wu-popover-content]', document.body)
      .doesNotExist('the second click closed it');
    assert.strictEqual(closes, 1, 'and reported the close');
  });

  test('a click outside closes it, a click inside the panel does not', async function (assert) {
    await render(hbs`
      <Woven::Popover>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body><button type="button" data-test-inside>Inside</button></:body>
      </Woven::Popover>
      <button type="button" data-test-outside>Outside</button>
    `);

    await click('[data-test-open]');
    await click(document.querySelector('[data-test-inside]'));
    assert
      .dom('[data-test-wu-popover-content]', document.body)
      .exists('a click inside keeps it open');

    await click('[data-test-outside]');
    assert
      .dom('[data-test-wu-popover-content]', document.body)
      .doesNotExist('a click outside closed it');
  });

  test('closing from inside the panel returns focus to the trigger', async function (assert) {
    await render(hbs`
      <Woven::Popover>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body><button type="button" data-test-inside>Inside</button></:body>
      </Woven::Popover>
    `);

    await click('[data-test-open]');
    const inside = document.querySelector('[data-test-inside]');
    inside.focus();
    await triggerKeyEvent(inside, 'keydown', 'Escape');

    assert.dom('[data-test-wu-popover-content]', document.body).doesNotExist();
    assert.strictEqual(
      document.activeElement,
      document.querySelector('[data-test-open]'),
      'focus is back on the trigger',
    );
  });

  test('Tab from the trigger enters the panel and leaves it after the trigger', async function (assert) {
    await render(hbs`
      <Woven::Popover>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body><button type="button" data-test-inside>Inside</button></:body>
      </Woven::Popover>
      <button type="button" data-test-after>After</button>
    `);

    const trigger = document.querySelector('[data-test-open]');
    await click(trigger);
    assert.strictEqual(document.activeElement, trigger, 'opening leaves focus on the trigger');

    await triggerKeyEvent(trigger, 'keydown', 'Tab');
    const inside = document.querySelector('[data-test-inside]');
    assert.strictEqual(document.activeElement, inside, 'Tab moved focus into the panel');
    assert.dom('[data-test-wu-popover-content]', document.body).exists('the panel stays open');

    await triggerKeyEvent(inside, 'keydown', 'Tab', { shiftKey: true });
    assert.strictEqual(document.activeElement, trigger, 'Shift+Tab returns to the trigger');

    await triggerKeyEvent(trigger, 'keydown', 'Tab');
    await triggerKeyEvent(inside, 'keydown', 'Tab');
    assert.strictEqual(
      document.activeElement,
      document.querySelector('[data-test-after]'),
      'Tab past the panel moves to the control after the trigger',
    );
  });

  test('Tab focuses a panel without controls, and Escape returns focus to the trigger', async function (assert) {
    await render(hbs`
      <Woven::Popover>
        <:trigger as |toggle|>
          <button type="button" data-test-open {{on "click" toggle}}>Open</button>
        </:trigger>
        <:body>Read only text</:body>
      </Woven::Popover>
    `);

    const trigger = document.querySelector('[data-test-open]');
    await click(trigger);
    await triggerKeyEvent(trigger, 'keydown', 'Tab');
    const panel = document.querySelector('[data-test-wu-popover-content]');
    assert.strictEqual(document.activeElement, panel, 'the panel itself took focus');
    assert.dom(panel).hasAttribute('tabindex', '-1');

    await triggerKeyEvent(panel, 'keydown', 'Escape');
    assert.dom('[data-test-wu-popover-content]', document.body).doesNotExist();
    assert.strictEqual(document.activeElement, trigger, 'focus is back on the trigger');
  });

  test('it follows the trigger when an ancestor scrolls', async function (assert) {
    const container = document.getElementById('ember-testing');
    const transform = container.style.transform;
    const width = container.style.width;
    container.style.transform = 'none';
    container.style.width = '100%';

    await render(hbs`
      <div data-test-scroller style="height: 200px; overflow: auto;">
        <div style="height: 80px;"></div>
        <Woven::Popover>
          <:trigger as |toggle|>
            <button type="button" data-test-open {{on "click" toggle}}>Open</button>
          </:trigger>
          <:body>Body</:body>
        </Woven::Popover>
        <div style="height: 600px;"></div>
      </div>
    `);

    await click('[data-test-open]');
    await nextFrame();
    const panel = document.querySelector('[data-test-wu-popover-content]');
    const trigger = document.querySelector('[data-test-open]');
    const before = panel.getBoundingClientRect().top;
    assert.ok(
      Math.abs(before - (trigger.getBoundingClientRect().bottom + 8)) < 1,
      'opens below the trigger',
    );

    const scroller = document.querySelector('[data-test-scroller]');
    scroller.scrollTop = 40;
    scroller.dispatchEvent(new Event('scroll'));
    await nextFrame();
    await settled();

    const after = panel.getBoundingClientRect().top;
    assert.ok(Math.abs(before - after - 40) < 1, 'moved up with the scroll');
    assert.ok(
      Math.abs(after - (trigger.getBoundingClientRect().bottom + 8)) < 1,
      'still below the trigger',
    );
    assert.dom('[data-test-wu-popover-content]', document.body).exists('not dismissed');

    container.style.transform = transform;
    container.style.width = width;
  });

  test('it closes once the trigger scrolls out of its clipping ancestor', async function (assert) {
    let closes = 0;
    this.onClose = () => closes++;
    await render(hbs`
      <div data-test-scroller style="height: 100px; overflow: auto;">
        <Woven::Popover @onClose={{this.onClose}}>
          <:trigger as |toggle|>
            <button type="button" data-test-open {{on "click" toggle}}>Open</button>
          </:trigger>
          <:body>Body</:body>
        </Woven::Popover>
        <div style="height: 600px;"></div>
      </div>
    `);

    await click('[data-test-open]');
    await nextFrame();

    document.querySelector('[data-test-scroller]').scrollTop = 400;
    window.dispatchEvent(new Event('resize'));
    await nextFrame();
    await settled();

    assert
      .dom('[data-test-wu-popover-content]', document.body)
      .doesNotExist('the anchor dismissed it');
    assert.strictEqual(closes, 1, 'and the close was reported');
  });

  test('a scroll frame still pending when it closes is dropped', async function (assert) {
    let closes = 0;
    this.onClose = () => closes++;
    await render(hbs`
      <div data-test-scroller style="height: 100px; overflow: auto;">
        <Woven::Popover @onClose={{this.onClose}}>
          <:trigger as |toggle|>
            <button type="button" data-test-open {{on "click" toggle}}>Open</button>
          </:trigger>
          <:body>Body</:body>
        </Woven::Popover>
        <div style="height: 600px;"></div>
      </div>
    `);

    await click('[data-test-open]');
    await nextFrame();

    document.querySelector('[data-test-scroller]').scrollTop = 400;
    window.dispatchEvent(new Event('resize'));
    await triggerKeyEvent(
      document.querySelector('[data-test-wu-popover-content]'),
      'keydown',
      'Escape',
    );
    await nextFrame();
    await settled();

    assert.strictEqual(closes, 1, 'only Escape closed it; no late dismiss followed');
  });
});
