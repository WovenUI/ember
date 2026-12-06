import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const GROUP = '[data-test-wu-btn-group]';

module('Integration | Component | woven/btn-group', function (hooks) {
  setupRenderingTest(hooks);

  test('without @attached it renders a spaced inline row from core utilities', async function (assert) {
    await render(hbs`<Woven::BtnGroup />`);

    assert.dom(GROUP).hasAttribute('class', 'flex inline x-center gap-2');
    assert.dom(GROUP).doesNotHaveClass('wu-btn-group');
  });

  test('@attached renders the kit wu-btn-group bar', async function (assert) {
    await render(hbs`<Woven::BtnGroup @attached={{true}} />`);

    assert.dom(GROUP).hasAttribute('class', 'wu-btn-group');
  });

  test('@attached false renders the spaced row', async function (assert) {
    await render(hbs`<Woven::BtnGroup @attached={{false}} />`);

    assert.dom(GROUP).hasAttribute('class', 'flex inline x-center gap-2');
  });

  test('the default block renders the buttons in order', async function (assert) {
    await render(hbs`
      <Woven::BtnGroup @attached={{true}}>
        <Woven::Button @text="Day" />
        <Woven::Button @active={{true}} @text="Week" />
        <Woven::Button @text="Month" />
      </Woven::BtnGroup>
    `);

    const buttons = [...document.querySelectorAll(`${GROUP} [data-test-wu-button]`)];
    assert.deepEqual(
      buttons.map((button) => button.textContent.trim()),
      ['Day', 'Week', 'Month'],
    );
    assert.dom(buttons[1]).hasAttribute('aria-pressed', 'true', 'the active button keeps its state');
  });

  test('attributes land on the group element', async function (assert) {
    await render(hbs`<Woven::BtnGroup role="group" class="extra" data-test-x />`);

    assert.dom(GROUP).hasClass('extra');
    assert.dom(GROUP).hasClass('flex');
    assert.dom(GROUP).hasAttribute('data-test-x');
    assert.dom(GROUP).hasAttribute('role', 'group');
  });
});
