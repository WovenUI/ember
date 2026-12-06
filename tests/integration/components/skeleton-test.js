import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const SKELETON = '[data-test-wu-skeleton]';
const GROUP = '[data-test-wu-skeleton-group]';

module('Integration | Component | woven/skeleton', function (hooks) {
  setupRenderingTest(hooks);

  test('with no arguments it renders the animated kit default block', async function (assert) {
    await render(hbs`<Woven::Skeleton />`);

    assert.dom(SKELETON).exists({ count: 1 });
    assert.dom(SKELETON).hasAttribute('class', 'wu-skeleton animated');
    assert.dom(SKELETON).doesNotHaveAttribute('style');
    assert.dom(GROUP).doesNotExist();
  });

  test('every skeleton is hidden from assistive technology', async function (assert) {
    await render(hbs`<Woven::Skeleton />`);

    assert.dom(SKELETON).hasAttribute('aria-hidden', 'true');
  });

  test('@shape text and title render the kit text shape', async function (assert) {
    for (const shape of ['text', 'title']) {
      this.set('shape', shape);
      await render(hbs`<Woven::Skeleton @shape={{this.shape}} />`);
      assert.dom(SKELETON).hasAttribute('class', 'wu-skeleton text animated', `${shape} renders text`);
    }
  });

  test('@shape circle renders the kit circle shape', async function (assert) {
    await render(hbs`<Woven::Skeleton @shape="circle" />`);

    assert.dom(SKELETON).hasAttribute('class', 'wu-skeleton circle animated');
  });

  test('@shape rect and unknown shapes render the default block', async function (assert) {
    for (const shape of ['rect', 'triangle']) {
      this.set('shape', shape);
      await render(hbs`<Woven::Skeleton @shape={{this.shape}} />`);
      assert.dom(SKELETON).hasAttribute('class', 'wu-skeleton animated', `${shape} renders the default`);
    }
  });

  test('@width sets the width custom property as a percentage', async function (assert) {
    const cases = { 25: '25%', 50: '50%', 75: '75%', full: '100%' };
    for (const [width, percent] of Object.entries(cases)) {
      this.set('width', width);
      await render(hbs`<Woven::Skeleton @width={{this.width}} />`);
      assert.dom(SKELETON).hasAttribute('style', `--wu-skeleton--Width: ${percent}`, `${width} renders ${percent}`);
    }
  });

  test('@width as a number works like the string key', async function (assert) {
    await render(hbs`<Woven::Skeleton @width={{50}} />`);

    assert.dom(SKELETON).hasAttribute('style', '--wu-skeleton--Width: 50%');
  });

  test('an unknown @width sets no style', async function (assert) {
    await render(hbs`<Woven::Skeleton @width="33" />`);

    assert.dom(SKELETON).doesNotHaveAttribute('style');
  });

  test('@lines above 1 renders that many text lines in a hidden group', async function (assert) {
    await render(hbs`<Woven::Skeleton @lines={{3}} />`);

    assert.dom(GROUP).exists({ count: 1 });
    assert.dom(GROUP).hasAttribute('aria-hidden', 'true');
    assert.dom(`${GROUP} ${SKELETON}`).exists({ count: 3 });
    for (const line of this.element.querySelectorAll(`${GROUP} ${SKELETON}`)) {
      assert.dom(line).hasAttribute('class', 'wu-skeleton text animated');
    }
  });

  test('@lines as a string still counts', async function (assert) {
    await render(hbs`<Woven::Skeleton @lines="2" />`);

    assert.dom(`${GROUP} ${SKELETON}`).exists({ count: 2 });
  });

  test('@lines of 1 renders a single skeleton, no group', async function (assert) {
    await render(hbs`<Woven::Skeleton @lines={{1}} @shape="circle" />`);

    assert.dom(GROUP).doesNotExist();
    assert.dom(SKELETON).exists({ count: 1 });
    assert.dom(SKELETON).hasClass('circle');
  });

  test('@width and @shape are ignored on the lines of a group', async function (assert) {
    await render(hbs`<Woven::Skeleton @lines={{2}} @width="50" @shape="circle" />`);

    assert.dom(`${GROUP} ${SKELETON}[style]`).doesNotExist();
    assert.dom(`${GROUP} .circle`).doesNotExist();
  });

  test('...attributes land on the single skeleton', async function (assert) {
    await render(hbs`<Woven::Skeleton class="extra" data-test-x />`);

    assert.dom(SKELETON).hasClass('extra');
    assert.dom(SKELETON).hasAttribute('data-test-x');
  });

  test('...attributes land on the group with @lines above 1', async function (assert) {
    await render(hbs`<Woven::Skeleton @lines={{2}} class="extra" data-test-x />`);

    assert.dom(GROUP).hasClass('extra');
    assert.dom(GROUP).hasAttribute('data-test-x');
    assert.dom(`${SKELETON}.extra`).doesNotExist();
  });
});
