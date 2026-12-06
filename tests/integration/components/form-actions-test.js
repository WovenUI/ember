import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-form-actions]';

module('Integration | Component | woven/form-actions', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the kit row by default', async function (assert) {
    await render(hbs`<Woven::FormActions />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-form-actions');
  });

  test('@align end adds the kit trailing modifier', async function (assert) {
    await render(hbs`<Woven::FormActions @align="end" />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-form-actions trailing');
  });

  test('@align between adds the core flex between utilities', async function (assert) {
    await render(hbs`<Woven::FormActions @align="between" />`);

    assert.dom(ROOT).hasAttribute('class', 'wu-form-actions flex between');
  });

  test('start and unknown alignments render the default', async function (assert) {
    for (const align of ['start', 'center', 'nope']) {
      this.set('align', align);
      await render(hbs`<Woven::FormActions @align={{this.align}} />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-form-actions', `${align} renders the default`);
    }
  });

  test('the default block renders the actions', async function (assert) {
    await render(hbs`
      <Woven::FormActions>
        <button type="button" data-test-cancel>Cancel</button>
        <button type="submit" data-test-save>Save</button>
      </Woven::FormActions>
    `);

    assert.dom(`${ROOT} [data-test-cancel]`).hasText('Cancel');
    assert.dom(`${ROOT} [data-test-save]`).hasText('Save');
  });

  test('attributes land on the root', async function (assert) {
    await render(hbs`<Woven::FormActions @align="end" class="extra" data-test-x />`);

    assert.dom(ROOT).hasClass('wu-form-actions');
    assert.dom(ROOT).hasClass('trailing');
    assert.dom(ROOT).hasClass('extra');
    assert.dom(ROOT).hasAttribute('data-test-x');
  });
});
