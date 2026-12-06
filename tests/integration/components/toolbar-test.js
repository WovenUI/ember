import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const TOOLBAR = '[data-test-wu-toolbar]';

module('Integration | Component | woven/toolbar', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a div with the kit toolbar class', async function (assert) {
    await render(hbs`<Woven::Toolbar />`);

    assert.strictEqual(this.element.querySelector(TOOLBAR).tagName, 'DIV');
    assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar');
  });

  test('@bordered adds boxed, both ways', async function (assert) {
    await render(hbs`<Woven::Toolbar @bordered={{true}} />`);
    assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar boxed');

    await render(hbs`<Woven::Toolbar @bordered={{false}} />`);
    assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar');
  });

  test('@size sm adds sm', async function (assert) {
    await render(hbs`<Woven::Toolbar @size="sm" />`);

    assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar sm');
  });

  test('other sizes render the default toolbar', async function (assert) {
    for (const size of ['xs', 'md', 'lg', 'xl', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Toolbar @size={{this.size}} />`);
      assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar', `${size} adds nothing`);
    }
  });

  test('@bordered and @size combine', async function (assert) {
    await render(hbs`<Woven::Toolbar @bordered={{true}} @size="sm" />`);

    assert.dom(TOOLBAR).hasAttribute('class', 'wu-toolbar boxed sm');
  });

  test('the default block renders the kit parts as given', async function (assert) {
    await render(hbs`
      <Woven::Toolbar>
        <div class="wu-toolbar-group" data-test-group><button type="button">Bold</button></div>
        <hr class="wu-toolbar-separator" />
        <div class="wu-toolbar-end" data-test-end>End</div>
      </Woven::Toolbar>
    `);

    assert.dom(`${TOOLBAR} > [data-test-group] button`).hasText('Bold');
    assert.dom(`${TOOLBAR} > .wu-toolbar-separator`).exists();
    assert.dom(`${TOOLBAR} > [data-test-end]`).hasText('End');
  });

  test('...attributes land on the root', async function (assert) {
    await render(hbs`<Woven::Toolbar class="extra" data-test-x role="toolbar" />`);

    assert.dom(TOOLBAR).hasClass('extra');
    assert.dom(TOOLBAR).hasClass('wu-toolbar');
    assert.dom(TOOLBAR).hasAttribute('data-test-x');
    assert.dom(TOOLBAR).hasAttribute('role', 'toolbar');
  });
});
