import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const LINK = '[data-test-wu-sidebar-link]';

module('Integration | Component | woven/sidebar-link', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders a kit button row', async function (assert) {
    await render(hbs`<Woven::SidebarLink @label="Units" />`);

    assert.dom(`button${LINK}`).hasAttribute('class', 'wu-sidebar-link');
    assert.dom(LINK).hasAttribute('type', 'button');
  });

  test('@label renders in the kit label span', async function (assert) {
    await render(hbs`<Woven::SidebarLink @label="Units" />`);

    assert.dom(`${LINK} .wu-sidebar-label`).hasText('Units');
  });

  test('the default block wins over @label', async function (assert) {
    await render(hbs`
      <Woven::SidebarLink @label="Ignored">Units <b data-test-count>3</b></Woven::SidebarLink>
    `);

    assert.dom(`${LINK} .wu-sidebar-label [data-test-count]`).hasText('3');
    assert.dom(`${LINK} .wu-sidebar-label`).doesNotIncludeText('Ignored');
  });

  test('@icon renders a glyph hidden from assistive technology', async function (assert) {
    await render(hbs`<Woven::SidebarLink @icon="▤" @label="Units" />`);

    assert.dom(`${LINK} > span[aria-hidden="true"]`).hasText('▤');
    assert.strictEqual(
      document.querySelector(LINK).firstElementChild,
      document.querySelector(`${LINK} > span[aria-hidden="true"]`),
      'the icon comes before the label',
    );
  });

  test('no @icon renders no icon span', async function (assert) {
    await render(hbs`<Woven::SidebarLink @label="Units" />`);

    assert.dom(`${LINK} [aria-hidden="true"]`).doesNotExist();
    assert.strictEqual(document.querySelector(LINK).childElementCount, 1);
  });

  test('@active sets aria-current page both ways', async function (assert) {
    this.set('active', true);
    await render(hbs`<Woven::SidebarLink @label="Units" @active={{this.active}} />`);
    assert.dom(LINK).hasAttribute('aria-current', 'page');

    this.set('active', false);
    await settled();
    assert.dom(LINK).doesNotHaveAttribute('aria-current');
  });

  test('@onClick receives the click event', async function (assert) {
    this.events = [];
    this.onClick = (event) => this.events.push(event);
    await render(hbs`<Woven::SidebarLink @label="Units" @onClick={{this.onClick}} />`);

    await click(LINK);

    assert.strictEqual(this.events.length, 1);
    assert.strictEqual(this.events[0].type, 'click');
    assert.strictEqual(this.events[0].target, document.querySelector(LINK));
  });

  test('a click without @onClick does not throw', async function (assert) {
    await render(hbs`<Woven::SidebarLink @label="Units" />`);

    await click(LINK);

    assert.dom(LINK).exists();
  });

  test('...attributes land on the button', async function (assert) {
    await render(hbs`<Woven::SidebarLink @label="Units" class="custom" data-test-x="1" />`);

    assert.dom(LINK).hasClass('wu-sidebar-link').hasClass('custom').hasAttribute('data-test-x', '1');
  });
});
