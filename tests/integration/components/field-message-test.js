import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const HINT = '[data-test-wu-field-hint]';
const ERROR = '[data-test-wu-field-error]';

module('Integration | Component | woven/field-message', function (hooks) {
  setupRenderingTest(hooks);

  test('without @hint it renders nothing', async function (assert) {
    await render(hbs`<div data-test-wrap><Woven::FieldMessage /></div>`);

    assert.dom(HINT).doesNotExist();
    assert.dom(ERROR).doesNotExist();
    assert.strictEqual(document.querySelector('[data-test-wrap]').children.length, 0);
  });

  test('@hint renders a plain kit message with @hintId', async function (assert) {
    await render(hbs`<Woven::FieldMessage @hint="Use your legal name." @hintId="hint-1" />`);

    assert.dom(HINT).hasText('Use your legal name.');
    assert.dom(HINT).hasAttribute('class', 'wu-field-message');
    assert.dom(HINT).hasAttribute('id', 'hint-1');
    assert.strictEqual(document.querySelector(HINT).tagName, 'P');
  });

  test('@status error renders the kit error message with @errorId', async function (assert) {
    await render(hbs`
      <Woven::FieldMessage @hint="Required" @status="error" @hintId="hint-1" @errorId="error-1" />
    `);

    assert.dom(ERROR).hasText('Required');
    assert.dom(ERROR).hasAttribute('class', 'wu-field-message error');
    assert.dom(ERROR).hasAttribute('id', 'error-1');
    assert.dom(HINT).doesNotExist();
  });

  test('the message returns to a hint when the status clears', async function (assert) {
    this.set('status', 'error');
    await render(hbs`<Woven::FieldMessage @hint="Hint" @status={{this.status}} />`);
    assert.dom(ERROR).exists();

    this.set('status', null);
    assert.dom(ERROR).doesNotExist();
    assert.dom(HINT).hasText('Hint');
  });

  test('an empty @hint renders nothing, whatever the status', async function (assert) {
    await render(hbs`<div data-test-wrap><Woven::FieldMessage @hint="" @status="error" /></div>`);

    assert.strictEqual(document.querySelector('[data-test-wrap]').children.length, 0);
  });

  test('@status success tones the hint success', async function (assert) {
    await render(hbs`<Woven::FieldMessage @hint="Looks good" @status="success" />`);

    assert.dom(HINT).hasAttribute('class', 'wu-field-message success');
  });

  test('@status warning tones the hint warning', async function (assert) {
    await render(hbs`<Woven::FieldMessage @hint="Check this" @status="warning" />`);

    assert.dom(HINT).hasAttribute('class', 'wu-field-message warning');
  });

  test('an unknown status leaves the hint untoned', async function (assert) {
    await render(hbs`<Woven::FieldMessage @hint="Hint" @status="nope" />`);

    assert.dom(HINT).hasAttribute('class', 'wu-field-message');
  });

  test('the message renders as a direct child of its wrapper', async function (assert) {
    await render(hbs`<div data-test-wrap><Woven::FieldMessage @hint="Hint" /></div>`);

    assert.dom(`[data-test-wrap] > ${HINT}`).exists();
  });
});
