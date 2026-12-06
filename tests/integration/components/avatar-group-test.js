import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const GROUP = '[data-test-wu-avatar-group]';

module('Integration | Component | woven/avatar-group', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the kit group class', async function (assert) {
    await render(hbs`<Woven::AvatarGroup />`);

    assert.dom(GROUP).hasAttribute('class', 'wu-avatar-group');
  });

  test('the default block renders the avatars inside the group', async function (assert) {
    await render(hbs`
      <Woven::AvatarGroup>
        <Woven::Avatar @initials="AM" />
        <Woven::Avatar @initials="SQ" />
        <Woven::Avatar @initials="+3" />
      </Woven::AvatarGroup>
    `);

    assert.dom(`${GROUP} [data-test-wu-avatar]`).exists({ count: 3 });
    const items = [...document.querySelectorAll(`${GROUP} [data-test-wu-avatar-initials]`)];
    assert.deepEqual(
      items.map((item) => item.textContent.trim()),
      ['AM', 'SQ', '+3'],
      'avatars keep their order',
    );
  });

  test('attributes land on the root, a group role and label included', async function (assert) {
    await render(hbs`
      <Woven::AvatarGroup role="group" aria-label="Assignees" class="extra" data-test-x>
        <Woven::Avatar @initials="AM" />
      </Woven::AvatarGroup>
    `);

    assert.dom(GROUP).hasClass('wu-avatar-group');
    assert.dom(GROUP).hasClass('extra');
    assert.dom(GROUP).hasAttribute('data-test-x');
    assert.dom(GROUP).hasAttribute('role', 'group');
    assert.dom(GROUP).hasAttribute('aria-label', 'Assignees');
  });
});
