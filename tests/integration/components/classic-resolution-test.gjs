import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';
import Button from '@wovenui/ember/components/button';
import AppButton from '@wovenui/ember/_app_/components/woven/button';

const Imported = <template><Button @text="gjs" data-test-gjs /></template>;

module('Integration | Component | classic and imported resolution', function (hooks) {
  setupRenderingTest(hooks);

  test('<Woven::Button> and the imported Button are one component', async function (assert) {
    // AppButton is the module app-js maps components/woven/button to, the one <Woven::Button> resolves to.
    assert.strictEqual(AppButton, Button, 'the app re-export is the flat module');

    this.Imported = Imported;
    await render(hbs`<Woven::Button @text="classic" data-test-classic /><this.Imported />`);

    assert.dom('[data-test-classic]').hasText('classic');
    assert.dom('[data-test-gjs]').hasText('gjs');
    assert
      .dom('[data-test-classic]')
      .hasAttribute('class', document.querySelector('[data-test-gjs]').getAttribute('class'));
  });
});
