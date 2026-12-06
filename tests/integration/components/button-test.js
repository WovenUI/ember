import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import Controller from '@ember/controller';

const ICON = '[data-test-wu-button-icon]';

module('Integration | Component | woven/button', function (hooks) {
  setupRenderingTest(hooks);

  test('@text renders the label when invoked self-closing', async function (assert) {
    await render(hbs`<Woven::Button @variant="secondary" @text="AI: off" />`);

    assert.dom('[data-test-wu-button]').exists();
    assert.dom('[data-test-wu-button]').hasText('AI: off');
  });

  test('block content renders the label', async function (assert) {
    await render(hbs`<Woven::Button @variant="brand">Send</Woven::Button>`);

    assert.dom('[data-test-wu-button]').hasText('Send');
  });

  test('variants map to CSS kit modifiers', async function (assert) {
    const cases = [
      ['brand', 'brand'],
      ['danger', 'danger'],
      ['secondary', 'subtle'],
      ['subtle', 'subtle'],
      ['ghost', 'quiet'],
      ['link', 'link'],
    ];
    for (const [variant, modifier] of cases) {
      this.set('variant', variant);
      await render(hbs`<Woven::Button @variant={{this.variant}} @text="Go" />`);
      assert.dom('.wu-btn').hasClass(modifier, `${variant} renders ${modifier}`);
    }
  });

  test('success, warning, info and unknown variants render no modifier', async function (assert) {
    for (const variant of ['success', 'warning', 'info', 'primary']) {
      this.set('variant', variant);
      await render(hbs`<Woven::Button @variant={{this.variant}} @text="Go" />`);
      assert.dom('.wu-btn').hasAttribute('class', 'wu-btn', `${variant} renders the default button`);
    }
  });

  test('sizes fold into sm and lg', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Button @size={{this.size}} @text="Go" />`);
      assert.dom('.wu-btn').hasClass(modifier, `${size} renders ${modifier}`);
    }
    await render(hbs`<Woven::Button @size="md" @text="Go" />`);
    assert.dom('.wu-btn').hasAttribute('class', 'wu-btn', 'md is the default');
  });

  test('@subtle adds subtle alongside the variant class', async function (assert) {
    await render(
      hbs`<Woven::Button @variant="danger" @subtle={{true}} @icon="trash" />`,
    );

    assert.dom('.wu-btn').hasClass('danger');
    assert.dom('.wu-btn').hasClass('subtle');
  });

  test('shapes map to icon and round', async function (assert) {
    await render(hbs`<Woven::Button @shape="square" @icon="trash" aria-label="Delete" />`);
    assert.dom('.wu-btn').hasClass('icon');
    assert.dom('.wu-btn').doesNotHaveClass('round');

    await render(hbs`<Woven::Button @shape="circle" @icon="x" aria-label="Close" />`);
    assert.dom('.wu-btn').hasClass('icon');
    assert.dom('.wu-btn').hasClass('round');
  });

  test('state lives in attributes, not classes', async function (assert) {
    await render(hbs`<Woven::Button @active={{true}} @text="Week" />`);
    assert.dom('.wu-btn').hasAttribute('aria-pressed', 'true');

    await render(hbs`<Woven::Button @active={{false}} @text="Day" />`);
    assert.dom('.wu-btn').hasAttribute('aria-pressed', 'false');

    await render(hbs`<Woven::Button @text="Plain" />`);
    assert.dom('.wu-btn').doesNotHaveAttribute('aria-pressed');

    await render(hbs`<Woven::Button @loading={{true}} @text="Saving" />`);
    assert.dom('.wu-btn').hasAttribute('aria-busy', 'true');
    assert.dom('.wu-btn').isDisabled('loading keeps the button disabled');
  });

  test('an icon-only self-closing button renders only the icon', async function (assert) {
    await render(hbs`<Woven::Button @variant="secondary" @icon="trash" />`);

    assert.dom(ICON).exists('icon span is rendered');
    assert.dom('[data-test-wu-button]').hasText('');
  });

  test('@icon with a phosphor name renders Woven::Icon inside the icon span', async function (assert) {
    await render(hbs`<Woven::Button @icon="trash" @text="Delete" />`);

    assert.dom(`${ICON} i.ph.ph-trash`).exists();
    assert.dom('[data-test-wu-button]').hasText('Delete');
  });

  test('@icon with a glyph renders the raw character', async function (assert) {
    await render(hbs`<Woven::Button @icon="★" @text="Star" />`);

    assert.dom(ICON).hasText('★');
    assert.dom(`${ICON} i`).doesNotExist();
  });

  test('a disabled button still renders its label', async function (assert) {
    await render(
      hbs`<Woven::Button @text="AI: off" @disabled={{true}} data-test-ai />`,
    );

    assert.dom('[data-test-ai]').isDisabled();
    assert.dom('[data-test-ai]').hasText('AI: off');
  });

  test('@href renders an anchor sharing the same innards', async function (assert) {
    await render(hbs`<Woven::Button @href="/x" @icon="eye" @text="View" />`);

    assert.dom('a.wu-btn').exists();
    assert.dom('a.wu-btn').hasText('View');
    assert.dom(`a.wu-btn ${ICON} i.ph.ph-eye`).exists();
  });

  test('a disabled anchor carries aria-disabled', async function (assert) {
    await render(hbs`<Woven::Button @href="/x" @disabled={{true}} @text="View" />`);

    assert.dom('a.wu-btn').hasAttribute('aria-disabled', 'true');
  });

  test('an anchor carries the test hook, and a disabled one leaves the tab order and does not navigate', async function (assert) {
    await render(hbs`<Woven::Button @href="#wu-nav-target" @text="View" />`);
    assert.dom('a.wu-btn').hasAttribute('data-test-wu-button');
    assert.dom('a.wu-btn').doesNotHaveAttribute('tabindex');

    await render(hbs`<Woven::Button @href="#wu-nav-target" @disabled={{true}} @text="View" />`);
    assert.dom('a.wu-btn').hasAttribute('tabindex', '-1');
    const event = new MouseEvent('click', { bubbles: true, cancelable: true });
    document.querySelector('a.wu-btn').dispatchEvent(event);
    assert.true(event.defaultPrevented, 'the click is cancelled');
  });

  test('a loading button shows the spinner even with the icon at the end', async function (assert) {
    await render(hbs`<Woven::Button @icon="eye" @iconPosition="end" @loading={{true}} @text="Save" />`);

    assert.dom(ICON).exists({ count: 1 });
    assert.dom(ICON).hasClass('wu-spinner');
  });

  test('@shape drops the label entirely', async function (assert) {
    await render(
      hbs`<Woven::Button @shape="square" @icon="trash" @text="Delete" />`,
    );

    assert.dom(ICON).exists();
    assert.dom('[data-test-wu-button]').hasText('');
  });

  // button-inner: the shared body of the button, anchor and LinkTo modes.
  const labelNode = (root, text) =>
    Array.from(root.childNodes).find(
      (node) => node.nodeType === Node.TEXT_NODE && node.textContent.trim() === text,
    );
  const isBefore = (a, b) =>
    Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);

  test('button-inner: no icon span without @icon, an icon block or @loading', async function (assert) {
    await render(hbs`<Woven::Button @text="Save" />`);

    assert.dom(ICON).doesNotExist();
    assert.dom('[data-test-wu-button]').hasText('Save');
  });

  test('button-inner: a start icon is a hidden span before the label', async function (assert) {
    await render(hbs`<Woven::Button @icon="eye" @text="View" />`);

    const button = this.element.querySelector('[data-test-wu-button]');
    const icon = button.querySelector(ICON);
    assert.dom(icon).hasAttribute('aria-hidden', 'true');
    assert.dom(icon).doesNotHaveClass('wu-spinner');
    assert.dom(`${ICON} i.ph.ph-eye`).exists();
    assert.true(isBefore(icon, labelNode(button, 'View')), 'icon comes first');
  });

  test('button-inner: @iconPosition start matches the default', async function (assert) {
    await render(hbs`<Woven::Button @icon="eye" @iconPosition="start" @text="View" />`);

    const button = this.element.querySelector('[data-test-wu-button]');
    assert.true(isBefore(button.querySelector(ICON), labelNode(button, 'View')));
  });

  test('button-inner: @iconPosition end puts the icon after the label', async function (assert) {
    await render(hbs`<Woven::Button @icon="arrow-right" @iconPosition="end" @text="Next" />`);

    const button = this.element.querySelector('[data-test-wu-button]');
    const icon = button.querySelector(ICON);
    assert.dom(ICON).exists({ count: 1 });
    assert.dom(icon).hasAttribute('aria-hidden', 'true');
    assert.dom(`${ICON} i.ph.ph-arrow-right`).exists();
    assert.true(isBefore(labelNode(button, 'Next'), icon), 'icon comes last');
  });

  test('button-inner: a glyph at the end renders the raw character', async function (assert) {
    await render(hbs`<Woven::Button @icon="»" @iconPosition="end" @text="Next" />`);

    const button = this.element.querySelector('[data-test-wu-button]');
    assert.dom(ICON).hasText('»');
    assert.dom(`${ICON} i`).doesNotExist();
    assert.true(isBefore(labelNode(button, 'Next'), button.querySelector(ICON)));
  });

  test('button-inner: the icon block fills the start icon span and wins over @icon', async function (assert) {
    await render(hbs`
      <Woven::Button @icon="eye" @text="View">
        <:icon><b data-test-own-icon>*</b></:icon>
      </Woven::Button>
    `);

    const button = this.element.querySelector('[data-test-wu-button]');
    assert.dom(ICON).exists({ count: 1 });
    assert.dom(`${ICON} [data-test-own-icon]`).exists();
    assert.dom(`${ICON} i`).doesNotExist();
    assert.true(isBefore(button.querySelector(ICON), labelNode(button, 'View')));
  });

  test('button-inner: the icon block alone renders the icon span', async function (assert) {
    await render(hbs`
      <Woven::Button @text="View">
        <:icon><b data-test-own-icon>*</b></:icon>
      </Woven::Button>
    `);

    assert.dom(`${ICON}[aria-hidden="true"] [data-test-own-icon]`).exists();
  });

  test('button-inner: the icon block renders at the end with @iconPosition end', async function (assert) {
    await render(hbs`
      <Woven::Button @iconPosition="end" @text="Next">
        <:icon><b data-test-own-icon>*</b></:icon>
      </Woven::Button>
    `);

    const button = this.element.querySelector('[data-test-wu-button]');
    assert.dom(ICON).exists({ count: 1 });
    assert.dom(`${ICON} [data-test-own-icon]`).exists();
    assert.true(isBefore(labelNode(button, 'Next'), button.querySelector(ICON)));
  });

  test('button-inner: @loading shows the small kit spinner at the start, even with no icon', async function (assert) {
    await render(hbs`<Woven::Button @loading={{true}} @text="Saving" />`);

    const button = this.element.querySelector('[data-test-wu-button]');
    const icon = button.querySelector(ICON);
    assert.dom(icon).hasAttribute('class', 'wu-spinner sm');
    assert.dom(icon).hasAttribute('aria-hidden', 'true');
    assert.dom(icon).hasText('');
    assert.true(isBefore(icon, labelNode(button, 'Saving')));
  });

  test('button-inner: @loading replaces the icon block and @icon with the spinner', async function (assert) {
    await render(hbs`
      <Woven::Button @loading={{true}} @icon="eye" @iconPosition="end" @text="Saving">
        <:icon><b data-test-own-icon>*</b></:icon>
      </Woven::Button>
    `);

    const button = this.element.querySelector('[data-test-wu-button]');
    assert.dom(ICON).exists({ count: 1 });
    assert.dom(ICON).hasClass('wu-spinner');
    assert.dom('[data-test-own-icon]').doesNotExist();
    assert.dom(`${ICON} i`).doesNotExist();
    assert.true(isBefore(button.querySelector(ICON), labelNode(button, 'Saving')), 'spinner moves to the start');
  });

  test('button-inner: the default block wins over @text', async function (assert) {
    await render(hbs`<Woven::Button @text="Ignored"><em data-test-own-label>Mine</em></Woven::Button>`);

    assert.dom('[data-test-wu-button] [data-test-own-label]').hasText('Mine');
    assert.dom('[data-test-wu-button]').doesNotIncludeText('Ignored');
  });

  test('button-inner: an icon-only shape drops the default block and keeps the icon block', async function (assert) {
    await render(hbs`
      <Woven::Button @shape="circle" aria-label="Star">
        <:icon><b data-test-own-icon>*</b></:icon>
        <:default><em data-test-own-label>Hidden</em></:default>
      </Woven::Button>
    `);

    assert.dom('[data-test-own-label]').doesNotExist();
    assert.dom(`${ICON} [data-test-own-icon]`).exists();
  });

  test('button-inner: the anchor mode renders the same start, end and loading branches', async function (assert) {
    await render(hbs`
      <Woven::Button @href="/a" @icon="eye" @text="Start" data-test-mode="start" />
      <Woven::Button @href="/b" @icon="★" @iconPosition="end" @text="End" data-test-mode="end" />
      <Woven::Button @href="/c" @loading={{true}} @text="Busy" data-test-mode="busy" />
    `);

    const start = this.element.querySelector('[data-test-mode="start"]');
    const end = this.element.querySelector('[data-test-mode="end"]');
    assert.dom(`a[data-test-mode="start"] ${ICON} i.ph.ph-eye`).exists();
    assert.true(isBefore(start.querySelector(ICON), labelNode(start, 'Start')));
    assert.dom(`a[data-test-mode="end"] ${ICON}`).hasText('★');
    assert.true(isBefore(labelNode(end, 'End'), end.querySelector(ICON)));
    assert.dom(`a[data-test-mode="busy"] ${ICON}`).hasAttribute('class', 'wu-spinner sm');
  });

  test('button-inner: the route mode renders the same icon, block and label', async function (assert) {
    this.owner.setupRouter();
    await render(hbs`
      <Woven::Button @route="leases.detail" @model="7" @icon="eye" @iconPosition="end" @text="Open" data-test-mode="route" />
      <Woven::Button @route="leases.detail" @model="8" data-test-mode="block">
        <:icon><b data-test-own-icon>*</b></:icon>
        <:default>Lease</:default>
      </Woven::Button>
    `);

    const route = this.element.querySelector('[data-test-mode="route"]');
    assert.strictEqual(route.tagName, 'A');
    assert.dom(route).hasAttribute('href', '/leases/7');
    assert.dom(`[data-test-mode="route"] ${ICON} i.ph.ph-eye`).exists();
    assert.true(isBefore(labelNode(route, 'Open'), route.querySelector(ICON)));
    assert.dom(`[data-test-mode="block"] ${ICON} [data-test-own-icon]`).exists();
    assert.dom('[data-test-mode="block"]').hasText('* Lease');
  });

  test('@block adds the w-full utility', async function (assert) {
    await render(hbs`<Woven::Button @block={{true}} @text="Continue" />`);

    assert.dom('.wu-btn').hasClass('w-full');
  });

  test('@type sets the native type and defaults to button', async function (assert) {
    await render(hbs`
      <Woven::Button @type="submit" @text="Save" data-test-kind="submit" />
      <Woven::Button @text="Cancel" data-test-kind="plain" />
    `);

    assert.dom('[data-test-kind="submit"]').hasAttribute('type', 'submit');
    assert.dom('[data-test-kind="plain"]').hasAttribute('type', 'button');
  });

  test('@models fills every dynamic segment and wins over @model', async function (assert) {
    this.owner.setupRouter();
    this.models = ['3', '9'];
    await render(
      hbs`<Woven::Button @route="properties.unit" @models={{this.models}} @model="1" @text="Unit" />`,
    );

    assert.dom('a.wu-btn').hasAttribute('href', '/properties/3/unit/9');
  });

  test('@query adds query params to the route link', async function (assert) {
    this.owner.register(
      'controller:leases.detail',
      class extends Controller {
        queryParams = ['tab'];
        tab = null;
      },
    );
    this.owner.setupRouter();
    this.query = { tab: 'notes' };
    await render(
      hbs`<Woven::Button @route="leases.detail" @model="7" @query={{this.query}} @text="Notes" />`,
    );

    assert.dom('a.wu-btn').hasAttribute('href', '/leases/7?tab=notes');
  });

  test('@onClick receives the click event; a disabled button is not clickable', async function (assert) {
    const events = [];
    this.onClick = (event) => events.push(event);
    await render(hbs`
      <Woven::Button @text="Go" @onClick={{this.onClick}} data-test-kind="live" />
      <Woven::Button @text="Stop" @disabled={{true}} @onClick={{this.onClick}} data-test-kind="off" />
    `);

    await click('[data-test-kind="live"]');

    assert.strictEqual(events.length, 1);
    assert.strictEqual(events[0].type, 'click');
    assert.dom('[data-test-kind="off"]').isDisabled();
  });
});
