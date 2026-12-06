import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  settled,
  triggerEvent,
} from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const LONG_HINT =
  'Three letter code such as AED or USD. It must match the currency the money actually arrived in.';

// Tooltips render into the body-level layer, outside the test container, so DOM assertions scope to body.
function placeTrigger(css, hint = LONG_HINT, placement) {
  const button = document.createElement('button');
  button.type = 'button';
  button.textContent = '?';
  button.dataset.tooltip = hint;
  button.dataset.testProbe = 'true';
  if (placement) button.dataset.tooltipPosition = placement;
  button.style.cssText = `position:fixed;z-index:9999;${css}`;
  document.body.append(button);
  return button;
}

async function showTooltipFor(button) {
  await triggerEvent(button, 'mouseover');

  return document.querySelector('.wu-tooltip');
}

module('Integration | Component | woven/tooltip-host', function (hooks) {
  setupRenderingTest(hooks);

  // The test container is scaled down by default, which would distort every
  // rectangle this suite measures.
  hooks.beforeEach(function () {
    this.container = document.getElementById('ember-testing');
    this.containerTransform = this.container.style.transform;
    this.containerWidth = this.container.style.width;
    this.container.style.transform = 'none';
    this.container.style.width = '100%';
  });

  hooks.afterEach(async function () {
    this.container.style.transform = this.containerTransform;
    this.container.style.width = this.containerWidth;
    document.querySelectorAll('[data-test-probe]').forEach((el) => el.remove());
    await settled();
  });

  test('the tooltip uses the core tooltip type: sm size, normal weight', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const tooltip = await showTooltipFor(placeTrigger('top:200px;left:200px;', 'Hint'));
    const rootSize = parseFloat(getComputedStyle(document.documentElement).fontSize);
    const style = getComputedStyle(tooltip);
    assert.strictEqual(parseFloat(style.fontSize), rootSize * 0.875, 'font size is the sm step');
    assert.strictEqual(style.fontWeight, '400', 'font weight is normal');
  });

  test('the tooltip uses the core tooltip box: 0.5em 1em padding, xs radius', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const tooltip = await showTooltipFor(placeTrigger('top:200px;left:200px;', 'Hint'));
    const rootSize = parseFloat(getComputedStyle(document.documentElement).fontSize);
    const style = getComputedStyle(tooltip);
    const fontSize = parseFloat(style.fontSize);
    assert.strictEqual(parseFloat(style.paddingTop), fontSize * 0.5, 'block padding is 0.5em');
    assert.strictEqual(parseFloat(style.paddingBottom), fontSize * 0.5, 'block padding is 0.5em');
    assert.strictEqual(parseFloat(style.paddingLeft), fontSize, 'inline padding is 1em');
    assert.strictEqual(parseFloat(style.paddingRight), fontSize, 'inline padding is 1em');
    assert.strictEqual(parseFloat(style.borderTopLeftRadius), rootSize * 0.25, 'radius is the xs step');
  });

  test('a tooltip at the right edge is pulled back inside the window', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:200px;right:2px;');
    const tooltip = await showTooltipFor(trigger);
    assert.ok(tooltip, 'the tooltip is shown');

    const box = tooltip.getBoundingClientRect();
    assert.ok(box.right <= window.innerWidth, 'its right edge is on screen');
    assert.ok(box.left >= 0, 'and it did not overshoot the other way');

    const arrow = tooltip
      .querySelector('.wu-tooltip-arrow')
      .getBoundingClientRect();
    const triggerBox = trigger.getBoundingClientRect();
    assert.ok(
      Math.abs(
        arrow.left + arrow.width / 2 - (triggerBox.left + triggerBox.width / 2),
      ) <= 14,
      'the arrow still points at the trigger',
    );
  });

  test('a tooltip at the left edge is pushed back inside the window', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:200px;left:2px;');
    const tooltip = await showTooltipFor(trigger);

    const box = tooltip.getBoundingClientRect();
    assert.ok(box.left >= 0, 'its left edge is on screen');
    assert.ok(box.right <= window.innerWidth, 'and it fits on the right too');
  });

  test('a side-placed tooltip at the edge flips clear of its own trigger', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:240px;right:2px;', LONG_HINT, 'end');
    const tooltip = await showTooltipFor(trigger);
    const box = tooltip.getBoundingClientRect();
    const triggerBox = trigger.getBoundingClientRect();

    assert.dom(tooltip).hasClass('m-left', 'it flipped to the side with room');
    assert.ok(box.right <= triggerBox.left, 'and does not cover the trigger');
  });

  test('the trigger points at the tooltip, and Escape dismisses it', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:200px;left:200px;', 'Short hint');
    const tooltip = await showTooltipFor(trigger);

    assert.strictEqual(
      trigger.getAttribute('aria-describedby'),
      tooltip.id,
      'the trigger describes itself with the tooltip',
    );

    const escape = new KeyboardEvent('keydown', {
      key: 'Escape',
      bubbles: true,
      cancelable: true,
    });
    trigger.dispatchEvent(escape);
    await settled();

    assert.dom('.wu-tooltip', document.body).doesNotExist('Escape dismissed it');
    assert.true(escape.defaultPrevented, 'and consumed the key, so a dialog stays open');
    assert.strictEqual(
      trigger.getAttribute('aria-describedby'),
      null,
      'and the link was cleaned up',
    );

    const idle = new KeyboardEvent('keydown', {
      key: 'Escape',
      bubbles: true,
      cancelable: true,
    });
    trigger.dispatchEvent(idle);
    assert.false(idle.defaultPrevented, 'with no tooltip showing, Escape is left alone');
  });

  test('a tooltip the flip cannot rescue is lifted by the fit modifier', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    // Above the 64px flip threshold, but too close to the top for a tall hint.
    const trigger = placeTrigger('top:70px;left:40%;', LONG_HINT, 'top');
    const tooltip = await showTooltipFor(trigger);

    assert.dom(tooltip).hasClass('m-top', 'the placement did not flip');
    assert.notStrictEqual(
      tooltip.style.getPropertyValue('--wu-tooltip--ShiftY'),
      '0px',
      'the fit modifier supplied the correction',
    );
    assert.ok(tooltip.getBoundingClientRect().top >= 0, 'and it is on screen');
  });

  test('it shows on keyboard focus, not only on hover', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:200px;left:200px;', 'Short hint');
    await triggerEvent(trigger, 'focusin');

    assert.dom('.wu-tooltip', document.body).hasText('Short hint');
  });

  test('a tap outside any trigger dismisses it on touch', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:200px;left:200px;', 'Short hint');
    await showTooltipFor(trigger);
    assert.dom('.wu-tooltip', document.body).exists('shown');

    await triggerEvent(document.body, 'touchstart');
    assert.dom('.wu-tooltip', document.body).doesNotExist('a tap elsewhere hid it');
  });

  test('a shift from one tooltip does not carry over to the next', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const atEdge = placeTrigger('top:200px;right:2px;');
    const shifted = await showTooltipFor(atEdge);
    assert.notStrictEqual(
      shifted.style.getPropertyValue('--wu-tooltip--ShiftX'),
      '0px',
      'the edge tooltip is shifted',
    );

    await triggerEvent(atEdge, 'mouseout');

    const middle = `top:${Math.round(window.innerHeight / 2)}px;left:${Math.round(
      window.innerWidth / 3,
    )}px;`;
    const roomy = placeTrigger(middle, 'Short');
    const tooltip = await showTooltipFor(roomy);

    const box = tooltip.getBoundingClientRect();
    assert.ok(box.left >= 0, 'the next tooltip starts inside the window');
    assert.ok(
      box.right <= window.innerWidth,
      'the next tooltip ends inside the window',
    );
    assert.strictEqual(
      tooltip.style.getPropertyValue('--wu-tooltip--ShiftX'),
      '0px',
      'and carries no leftover shift',
    );
  });

  test('each placement resolves to its physical side and anchors on the trigger', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const top = Math.round(window.innerHeight / 2);
    const left = Math.round(window.innerWidth / 2) - 100;
    const near = (actual, expected) => Math.abs(parseFloat(actual) - expected) < 0.5;
    const cases = [
      ['top-start', 'm-top-left', (s, r) => near(s.left, r.left + Math.min(16, r.width / 2) + 16) && near(s.top, r.top - 8)],
      ['top-end', 'm-top-right', (s, r) => near(s.left, r.right - Math.min(16, r.width / 2) - 16) && near(s.top, r.top - 8)],
      ['bottom-start', 'm-bottom-left', (s, r) => near(s.left, r.left + Math.min(16, r.width / 2) + 16) && near(s.top, r.bottom + 8)],
      ['bottom-end', 'm-bottom-right', (s, r) => near(s.left, r.right - Math.min(16, r.width / 2) - 16) && near(s.top, r.bottom + 8)],
      ['bottom', 'm-bottom', (s, r) => near(s.left, r.left + r.width / 2) && near(s.top, r.bottom + 8)],
      ['end', 'm-right', (s, r) => near(s.left, r.right + 8) && near(s.top, r.top + r.height / 2)],
      ['start', 'm-left', (s, r) => near(s.right, window.innerWidth - r.left + 8) && near(s.top, r.top + r.height / 2)],
    ];

    for (const [placement, modifier, anchored] of cases) {
      const trigger = placeTrigger(`top:${top}px;left:${left}px;`, 'Short', placement);
      const tooltip = await showTooltipFor(trigger);
      assert.dom(tooltip).hasClass(modifier, `${placement} renders ${modifier}`);
      assert.true(
        anchored(tooltip.style, trigger.getBoundingClientRect()),
        `${placement} is positioned against the trigger`,
      );
      await triggerEvent(trigger, 'mouseout');
      trigger.remove();
    }
  });

  test('a corner placement with no room on its side flips to the other corner', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const atLeft = placeTrigger('top:300px;left:2px;', 'Short', 'top-start');
    assert.dom(await showTooltipFor(atLeft)).hasClass('m-top-right');
    await triggerEvent(atLeft, 'mouseout');

    const atRight = placeTrigger('top:300px;right:2px;', 'Short', 'bottom-end');
    assert.dom(await showTooltipFor(atRight)).hasClass('m-bottom-left');
  });

  test('a top tooltip at the top edge flips below, a bottom one at the bottom edge flips above', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const atTop = placeTrigger('top:10px;left:400px;', 'Short', 'top');
    assert.dom(await showTooltipFor(atTop)).hasClass('m-bottom');
    await triggerEvent(atTop, 'mouseout');

    const atBottom = placeTrigger('bottom:10px;left:400px;', 'Short', 'bottom');
    assert.dom(await showTooltipFor(atBottom)).hasClass('m-top');
  });

  test('a side tooltip with no room on either side moves to the block axis', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const wide = 'left:100px;width:calc(100vw - 200px);';
    const upper = placeTrigger(`top:100px;${wide}`, 'Short', 'start');
    assert.dom(await showTooltipFor(upper)).hasClass('m-bottom', 'in the upper half it goes below');
    await triggerEvent(upper, 'mouseout');

    const lower = placeTrigger(`bottom:100px;${wide}`, 'Short', 'end');
    assert.dom(await showTooltipFor(lower)).hasClass('m-top', 'in the lower half it goes above');
  });

  test('an unknown position renders on top', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short', 'diagonal');
    assert.dom(await showTooltipFor(trigger)).hasClass('m-top');
  });

  const SURFACES = {
    light: { background: 'rgb(255, 255, 255)', color: 'rgb(26, 26, 26)' },
    dark: { background: 'rgb(46, 46, 46)', color: 'rgb(241, 241, 241)' },
  };

  for (const theme of ['light', 'dark']) {
    for (const page of ['light', 'dark']) {
      test(`data-tooltip-theme="${theme}" keeps the ${theme} surface on a ${page} page`, async function (assert) {
        const root = document.documentElement;
        const pageTheme = root.getAttribute('data-theme');
        root.setAttribute('data-theme', page);
        try {
          await render(hbs`<Woven::TooltipHost />`);

          const trigger = placeTrigger('top:300px;left:400px;', 'Short');
          trigger.dataset.tooltipTheme = theme;
          const tooltip = await showTooltipFor(trigger);
          assert.dom(tooltip).hasClass('m-surface');
          assert.dom(tooltip).hasAttribute('data-theme', theme);

          const style = getComputedStyle(tooltip);
          const arrow = getComputedStyle(tooltip.querySelector('.wu-tooltip-arrow'));
          assert.strictEqual(style.backgroundColor, SURFACES[theme].background, 'background');
          assert.strictEqual(style.color, SURFACES[theme].color, 'text');
          assert.strictEqual(arrow.backgroundColor, SURFACES[theme].background, 'arrow');
        } finally {
          if (pageTheme === null) root.removeAttribute('data-theme');
          else root.setAttribute('data-theme', pageTheme);
        }
      });
    }
  }

  test('an unknown data-tooltip-theme keeps the default tooltip', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    trigger.dataset.tooltipTheme = 'sepia';
    const tooltip = await showTooltipFor(trigger);
    assert.dom(tooltip).doesNotHaveClass('m-surface');
    assert.dom(tooltip).doesNotHaveAttribute('data-theme');
  });

  test('without data-tooltip-theme the tooltip has no theme of its own', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const tooltip = await showTooltipFor(placeTrigger('top:300px;left:400px;', 'Short'));
    assert.dom(tooltip).doesNotHaveClass('m-surface');
    assert.dom(tooltip).doesNotHaveAttribute('data-theme');
  });

  test('a trigger with empty data-tooltip shows nothing', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', '');
    await triggerEvent(trigger, 'mouseover');
    assert.dom('.wu-tooltip', document.body).doesNotExist();
    assert.false(trigger.hasAttribute('aria-describedby'));
  });

  test('hovering the shown trigger again keeps its tooltip', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    await showTooltipFor(trigger);
    trigger.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }));

    assert.strictEqual(
      trigger.getAttribute('aria-describedby'),
      'wu-tooltip-active',
      'the repeat hover did not release the trigger',
    );
    await settled();
    assert.dom('.wu-tooltip', document.body).hasText('Short');
  });

  test('hovering anything that is not a trigger hides it', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    await showTooltipFor(trigger);
    assert.dom('.wu-tooltip', document.body).exists('shown');

    await triggerEvent(document.body, 'mouseover');
    assert.dom('.wu-tooltip', document.body).doesNotExist('hidden');
  });

  test('focus leaving the trigger hides it', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    await triggerEvent(trigger, 'focusin');
    assert.dom('.wu-tooltip', document.body).exists('shown on focus');

    await triggerEvent(trigger, 'focusout');
    assert.dom('.wu-tooltip', document.body).doesNotExist('hidden on blur');
  });

  test('scroll and resize hide a visible tooltip', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    await showTooltipFor(trigger);
    window.dispatchEvent(new Event('scroll'));
    await settled();
    assert.dom('.wu-tooltip', document.body).doesNotExist('scroll hid it');

    await showTooltipFor(trigger);
    assert.dom('.wu-tooltip', document.body).exists('shown again');
    window.dispatchEvent(new Event('resize'));
    await settled();
    assert.dom('.wu-tooltip', document.body).doesNotExist('resize hid it');
  });

  test('leaving the trigger before the delay cancels the tooltip', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    trigger.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }));
    trigger.dispatchEvent(
      new MouseEvent('mouseout', { bubbles: true, relatedTarget: document.body }),
    );
    await settled();

    assert.dom('.wu-tooltip', document.body).doesNotExist();
    assert.false(trigger.hasAttribute('aria-describedby'));
  });

  test('a trigger removed during the delay never shows', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    trigger.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }));
    trigger.remove();
    await settled();

    assert.dom('.wu-tooltip', document.body).doesNotExist();
  });

  test('the tooltip follows live data-tooltip changes and hides when it is removed', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const trigger = placeTrigger('top:300px;left:400px;', 'Short');
    await showTooltipFor(trigger);

    trigger.dataset.tooltip = 'Updated';
    await new Promise((resolve) => setTimeout(resolve, 0));
    await settled();
    assert.dom('.wu-tooltip', document.body).hasText('Updated');

    trigger.removeAttribute('data-tooltip');
    await new Promise((resolve) => setTimeout(resolve, 0));
    await settled();
    assert.dom('.wu-tooltip', document.body).doesNotExist();
  });

  test('without an anchor rectangle it renders on top with no inline position', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    const service = this.owner.lookup('service:tooltip');
    service.content = 'Unanchored';
    await settled();

    const tooltip = document.querySelector('.wu-tooltip');
    assert.dom(tooltip).hasClass('m-top');
    assert.strictEqual(tooltip.style.left, '', 'no left');
    assert.strictEqual(tooltip.style.top, '', 'no top');
    assert.strictEqual(tooltip.style.bottom, '', 'no bottom');

    service.hide();
    await settled();
  });

  test('a bottom tooltip the flip leaves in place is lifted back above the bottom edge', async function (assert) {
    await render(hbs`<Woven::TooltipHost />`);

    // The trigger ends 65px above the bottom: just outside the 64px flip margin.
    const trigger = placeTrigger(
      'top:calc(100vh - 85px);height:20px;min-height:0;box-sizing:border-box;left:40%;',
      `${LONG_HINT} ${LONG_HINT}`,
      'bottom',
    );
    const tooltip = await showTooltipFor(trigger);

    assert.dom(tooltip).hasClass('m-bottom', 'the placement did not flip');
    assert.true(
      parseFloat(tooltip.style.getPropertyValue('--wu-tooltip--ShiftY')) < 0,
      'the fit modifier moved it up',
    );
    assert.ok(
      tooltip.getBoundingClientRect().bottom <= window.innerHeight,
      'and it is on screen',
    );
  });

  test('tooltip-fit caps an element wider than the viewport', async function (assert) {
    this.rect = { left: 0, top: 100, right: 10, bottom: 110, width: 10, height: 10 };
    await render(hbs`
      <div
        data-test-wide
        style="position:fixed;left:0;top:100px;width:3000px;"
        {{tooltip-fit this.rect "Wide" "top"}}
      >Wide</div>
    `);

    const element = document.querySelector('[data-test-wide]');
    assert.strictEqual(
      element.style.maxInlineSize,
      `${window.innerWidth - 16}px`,
      'capped to the viewport minus both edges',
    );
    assert.ok(
      element.getBoundingClientRect().width <= window.innerWidth - 16,
      'and the cap applies',
    );
  });
});
