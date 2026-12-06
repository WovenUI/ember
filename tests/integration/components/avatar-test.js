import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const AVATAR = '[data-test-wu-avatar]';
const IMAGE = '[data-test-wu-avatar-image]';
const INITIALS = '[data-test-wu-avatar-initials]';
const ICON = '[data-test-wu-avatar-icon]';
const SRC = 'data:image/gif;base64,R0lGODlhAQABAAAAACw=';

module('Integration | Component | woven/avatar', function (hooks) {
  setupRenderingTest(hooks);

  test('@src renders an image with @alt and ignores initials and icon', async function (assert) {
    this.src = SRC;
    await render(
      hbs`<Woven::Avatar @src={{this.src}} @alt="Amira Khan" @initials="AK" @icon="★" />`,
    );

    assert.dom(IMAGE).hasAttribute('src', SRC);
    assert.dom(IMAGE).hasAttribute('alt', 'Amira Khan');
    assert.dom(INITIALS).doesNotExist();
    assert.dom(ICON).doesNotExist();
    assert.dom(AVATAR).doesNotHaveAttribute('role', 'an image needs no role on the root');
    assert.dom(AVATAR).doesNotHaveAttribute('aria-label');
  });

  test('an image without @alt gets an empty alt, never the initials', async function (assert) {
    this.src = SRC;
    await render(hbs`<Woven::Avatar @src={{this.src}} @initials="AK" />`);

    assert.dom(IMAGE).hasAttribute('alt', '');
  });

  test('@initials render as text with role img and the initials as the name', async function (assert) {
    await render(hbs`<Woven::Avatar @initials="AM" />`);

    assert.dom(INITIALS).hasText('AM');
    assert.dom(IMAGE).doesNotExist();
    assert.dom(AVATAR).hasAttribute('role', 'img');
    assert.dom(AVATAR).hasAttribute('aria-label', 'AM');
  });

  test('@alt wins over @initials as the accessible name', async function (assert) {
    await render(hbs`<Woven::Avatar @initials="AM" @alt="Amira Malik" />`);

    assert.dom(AVATAR).hasAttribute('aria-label', 'Amira Malik');
  });

  test('@icon renders when there is neither image nor initials, hidden from assistive technology', async function (assert) {
    await render(hbs`<Woven::Avatar @icon="★" @alt="Starred" />`);

    assert.dom(ICON).hasText('★');
    assert.dom(ICON).hasAttribute('aria-hidden', 'true');
    assert.dom(AVATAR).hasAttribute('role', 'img');
    assert.dom(AVATAR).hasAttribute('aria-label', 'Starred');
  });

  test('initials win over the icon', async function (assert) {
    await render(hbs`<Woven::Avatar @initials="AM" @icon="★" />`);

    assert.dom(INITIALS).exists();
    assert.dom(ICON).doesNotExist();
  });

  test('an icon without a name has no role or label', async function (assert) {
    await render(hbs`<Woven::Avatar @icon="★" />`);

    assert.dom(AVATAR).doesNotHaveAttribute('role');
    assert.dom(AVATAR).doesNotHaveAttribute('aria-label');
  });

  test('sizes fold into sm and lg; md and unknown sizes render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Avatar @size={{this.size}} @initials="A" />`);
      assert.dom(AVATAR).hasAttribute('class', `wu-avatar ${modifier}`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Avatar @size={{this.size}} @initials="A" />`);
      assert.dom(AVATAR).hasAttribute('class', 'wu-avatar', `${size} renders the default`);
    }
  });

  test('@square adds tile, and a size comes before it', async function (assert) {
    await render(hbs`<Woven::Avatar @square={{true}} @size="lg" @initials="SQ" />`);
    assert.dom(AVATAR).hasAttribute('class', 'wu-avatar lg tile');

    await render(hbs`<Woven::Avatar @square={{false}} @initials="SQ" />`);
    assert.dom(AVATAR).doesNotHaveClass('tile');
  });

  test('@status maps to the presence word and joins the accessible name', async function (assert) {
    const cases = {
      success: 'online',
      warning: 'away',
      danger: 'busy',
      secondary: 'offline',
      brand: 'offline',
      info: 'offline',
    };
    for (const [status, word] of Object.entries(cases)) {
      this.set('status', status);
      await render(hbs`<Woven::Avatar @status={{this.status}} @initials="AM" />`);
      assert.dom(AVATAR).hasAttribute('data-status', word, `${status} is ${word}`);
      assert.dom(AVATAR).hasAttribute('aria-label', `AM, ${word}`);
    }
  });

  test('an unknown or missing @status renders no presence dot', async function (assert) {
    await render(hbs`<Woven::Avatar @status="nope" @initials="AM" />`);
    assert.dom(AVATAR).doesNotHaveAttribute('data-status');
    assert.dom(AVATAR).hasAttribute('aria-label', 'AM');

    await render(hbs`<Woven::Avatar @initials="AM" />`);
    assert.dom(AVATAR).doesNotHaveAttribute('data-status');
  });

  test('an image with a status carries the presence word in its alt', async function (assert) {
    this.src = SRC;
    await render(
      hbs`<Woven::Avatar @src={{this.src}} @alt="Amira" @status="success" />`,
    );

    assert.dom(IMAGE).hasAttribute('alt', 'Amira, online');
    assert.dom(AVATAR).hasAttribute('data-status', 'online');
  });

  test('a status alone names the avatar with the presence word', async function (assert) {
    await render(hbs`<Woven::Avatar @status="danger" />`);

    assert.dom(AVATAR).hasAttribute('role', 'img');
    assert.dom(AVATAR).hasAttribute('aria-label', 'busy');
  });

  test('attributes land on the root', async function (assert) {
    await render(hbs`<Woven::Avatar @initials="A" class="extra" data-test-x />`);

    assert.dom(AVATAR).hasClass('wu-avatar');
    assert.dom(AVATAR).hasClass('extra');
    assert.dom(AVATAR).hasAttribute('data-test-x');
  });
});
