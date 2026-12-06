import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled, triggerEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import { resetDialogStateForTesting } from '@wovenui/ember/utils/dialog-focus';

const NAV = '[data-test-wu-sidebar]';
const DRAWER = '[data-test-wu-sidebar-drawer]';
// Above the drawer's top edge, so the click lands on the backdrop whatever the drawer width.
const OUTSIDE = { clientX: 0, clientY: -1 };

module('Integration | Component | woven/sidebar', function (hooks) {
  setupRenderingTest(hooks);

  // Stubs the md query so both modes render whatever the test viewport is.
  hooks.beforeEach(function () {
    this.originalMatchMedia = window.matchMedia;
    this.narrow = false;
    this.mediaListeners = [];
    window.matchMedia = (query) => ({
      matches: this.narrow,
      media: query,
      addEventListener: (type, listener) => this.mediaListeners.push(listener),
      removeEventListener: (type, listener) => {
        this.mediaListeners = this.mediaListeners.filter((l) => l !== listener);
      },
    });
    this.dismissed = 0;
    this.onDismiss = () => {
      this.dismissed += 1;
    };
  });

  hooks.afterEach(function () {
    window.matchMedia = this.originalMatchMedia;
    resetDialogStateForTesting();
  });

  test('it renders a nav named Main by default', async function (assert) {
    await render(hbs`<Woven::Sidebar />`);

    assert.dom(`nav${NAV}`).hasAttribute('class', 'wu-sidebar');
    assert.dom(NAV).hasAttribute('aria-label', 'Main');
    assert.dom(DRAWER).doesNotExist();
  });

  test('@label names the nav', async function (assert) {
    await render(hbs`<Woven::Sidebar @label="Settings" />`);

    assert.dom(NAV).hasAttribute('aria-label', 'Settings');
  });

  test('collapsed, pinned and animated add their kit modifiers', async function (assert) {
    for (const flag of ['collapsed', 'pinned', 'animated']) {
      this.set('flags', { [flag]: true });
      await render(hbs`
        <Woven::Sidebar
          @collapsed={{this.flags.collapsed}}
          @pinned={{this.flags.pinned}}
          @animated={{this.flags.animated}}
        />
      `);
      assert.dom(NAV).hasAttribute('class', `wu-sidebar ${flag}`, `${flag} renders its modifier`);
    }

    await render(hbs`<Woven::Sidebar @collapsed={{true}} @pinned={{true}} @animated={{true}} />`);
    assert.dom(NAV).hasAttribute('class', 'wu-sidebar collapsed pinned animated');
  });

  test('@brandTitle and @brandSubtitle render the header', async function (assert) {
    await render(hbs`<Woven::Sidebar @brandTitle="WovenUI" @brandSubtitle="Ember kit" />`);

    assert.dom(`${NAV} > .wu-sidebar-header .wu-title.sm`).hasText('WovenUI');
    assert.dom(`${NAV} .wu-sidebar-header .text-muted`).hasText('Ember kit');
  });

  test('@brandTitle alone renders no subtitle line', async function (assert) {
    await render(hbs`<Woven::Sidebar @brandTitle="WovenUI" />`);

    assert.dom('.wu-sidebar-header .wu-title').hasText('WovenUI');
    assert.dom('.wu-sidebar-header .text-muted').doesNotExist();
  });

  test('no brand renders no header', async function (assert) {
    await render(hbs`<Woven::Sidebar @brandSubtitle="Orphan" />`);

    assert.dom('.wu-sidebar-header').doesNotExist();
  });

  test('the brand block replaces the brand title', async function (assert) {
    await render(hbs`
      <Woven::Sidebar @brandTitle="Ignored">
        <:brand><img alt="Logo" data-test-logo /></:brand>
        <:default>Nav</:default>
      </Woven::Sidebar>
    `);

    assert.dom('.wu-sidebar-header [data-test-logo]').exists();
    assert.dom('.wu-sidebar-header .wu-title').doesNotExist();
    assert.dom(NAV).doesNotIncludeText('Ignored');
  });

  test('the default block renders the navigation content', async function (assert) {
    await render(hbs`
      <Woven::Sidebar @brandTitle="Kit">
        <ul class="wu-sidebar-list" data-test-nav-list><li>Units</li></ul>
      </Woven::Sidebar>
    `);

    assert.dom(`${NAV} > [data-test-nav-list]`).hasText('Units');
  });

  test('the footer block renders last, and none without it', async function (assert) {
    await render(hbs`
      <Woven::Sidebar>
        <:default><ul data-test-nav-list></ul></:default>
        <:footer>12 pages</:footer>
      </Woven::Sidebar>
    `);
    const nav = document.querySelector(NAV);
    assert.dom('.wu-sidebar-footer').hasText('12 pages');
    assert.strictEqual(nav.lastElementChild, document.querySelector('.wu-sidebar-footer'));

    await render(hbs`<Woven::Sidebar>Nav</Woven::Sidebar>`);
    assert.dom('.wu-sidebar-footer').doesNotExist();
  });

  test('a dismissible sidebar stays an inline nav above md', async function (assert) {
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @open={{true}} @onDismiss={{this.onDismiss}} />`);

    assert.dom(DRAWER).doesNotExist();
    assert.dom(NAV).exists();
    assert.strictEqual(document.querySelector(NAV).closest('dialog'), null, 'not inside a dialog');
  });

  test('below md a non-dismissible sidebar stays inline', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @open={{true}} />`);

    assert.dom(DRAWER).doesNotExist();
    assert.dom(NAV).exists();
  });

  test('below md a dismissible sidebar renders in a closed drawer dialog', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @brandTitle="Kit" />`);

    assert.dom(`dialog${DRAWER}`).hasAttribute('class', 'wu-drawer inline-start sm animated');
    assert.dom(DRAWER).hasAttribute('aria-label', 'Main');
    assert.dom(DRAWER).doesNotHaveAttribute('open');
    assert.dom(`${DRAWER} > nav${NAV}`).hasAttribute('class', 'wu-sidebar');
    assert.dom(`${DRAWER} .wu-sidebar-header .wu-title`).hasText('Kit');
  });

  test('@label names both the drawer and the nav', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @label="Site" />`);

    assert.dom(DRAWER).hasAttribute('aria-label', 'Site');
    assert.dom(NAV).hasAttribute('aria-label', 'Site');
  });

  test('@open opens and closes the drawer as a modal dialog', async function (assert) {
    this.narrow = true;
    this.set('open', false);
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @open={{this.open}} @onDismiss={{this.onDismiss}} />`);
    assert.dom(DRAWER).doesNotHaveAttribute('open');

    this.set('open', true);
    await settled();
    assert.true(document.querySelector(DRAWER).matches(':modal'), 'it opens as a modal');

    this.set('open', false);
    await settled();
    assert.dom(DRAWER).doesNotHaveAttribute('open');
    assert.strictEqual(this.dismissed, 0, 'closing from @open is not a dismiss');
  });

  test('Escape reports a dismiss and the caller decides', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @open={{true}} @onDismiss={{this.onDismiss}} />`);

    await triggerEvent(DRAWER, 'cancel');

    assert.strictEqual(this.dismissed, 1);
    assert.true(document.querySelector(DRAWER).open, 'it stays open until the caller closes it');
  });

  test('a backdrop click reports a dismiss, a click inside does not', async function (assert) {
    this.narrow = true;
    await render(hbs`
      <Woven::Sidebar @dismissible={{true}} @open={{true}} @onDismiss={{this.onDismiss}}>
        <button type="button" data-test-inside>Units</button>
      </Woven::Sidebar>
    `);

    await click('[data-test-inside]', OUTSIDE);
    assert.strictEqual(this.dismissed, 0, 'a click inside is ignored');

    await click(DRAWER, OUTSIDE);
    assert.strictEqual(this.dismissed, 1, 'the backdrop click reported a dismiss');
  });

  test('a dismiss without @onDismiss does not throw', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @open={{true}} />`);

    await triggerEvent(DRAWER, 'cancel');

    assert.dom(DRAWER).exists();
  });

  test('the drawer has its own layer for overlays inside it', async function (assert) {
    this.narrow = true;
    await render(hbs`
      <Woven::Sidebar @dismissible={{true}} @open={{true}} @onDismiss={{this.onDismiss}}>
        <button type="button" data-test-inside>Units</button>
      </Woven::Sidebar>
    `);

    const drawer = document.querySelector(DRAWER);
    const layer = drawer.querySelector(':scope > .wu-layer');
    assert.ok(layer, 'the drawer renders a layer');
    assert.strictEqual(drawer.lastElementChild, layer);
    const service = this.owner.lookup('service:layer');
    assert.strictEqual(service.elementFor(document.querySelector('[data-test-inside]')), layer);
  });

  test('crossing the md breakpoint switches between drawer and inline nav', async function (assert) {
    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} @brandTitle="Kit" />`);
    assert.dom(DRAWER).exists();

    this.mediaListeners.forEach((listener) => listener({ matches: false }));
    await settled();
    assert.dom(DRAWER).doesNotExist('wide renders inline');
    assert.dom(NAV).exists();

    this.mediaListeners.forEach((listener) => listener({ matches: true }));
    await settled();
    assert.dom(DRAWER).exists('narrow renders the drawer again');
  });

  test('it stops listening to the media query when destroyed', async function (assert) {
    this.set('show', true);
    await render(hbs`{{#if this.show}}<Woven::Sidebar />{{/if}}`);
    assert.strictEqual(this.mediaListeners.length, 1);

    this.set('show', false);
    await settled();
    assert.strictEqual(this.mediaListeners.length, 0);
  });

  test('...attributes land on the nav in both modes', async function (assert) {
    await render(hbs`<Woven::Sidebar class="custom" data-test-x="1" />`);
    assert.dom(NAV).hasClass('wu-sidebar').hasClass('custom').hasAttribute('data-test-x', '1');

    this.narrow = true;
    await render(hbs`<Woven::Sidebar @dismissible={{true}} class="custom" data-test-x="2" />`);
    assert.dom(`${DRAWER} > ${NAV}`).hasClass('custom').hasAttribute('data-test-x', '2');
    assert.dom(DRAWER).doesNotHaveClass('custom');
  });
});
