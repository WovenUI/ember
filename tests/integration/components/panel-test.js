import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-panel]';
const HEADER = '[data-test-wu-panel-header]';
const BODY = '[data-test-wu-panel-body]';
const FOOTER = '[data-test-wu-panel-footer]';

module('Integration | Component | woven/panel', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders the kit panel', async function (assert) {
    await render(hbs`<Woven::Panel>Body</Woven::Panel>`);

    assert.dom(ROOT).hasAttribute('class', 'wu-panel');
  });

  test('@title renders an h3 in the header', async function (assert) {
    await render(hbs`<Woven::Panel @title="Filters">Body</Woven::Panel>`);

    assert.dom(HEADER).hasClass('wu-panel-header');
    assert.dom(`${HEADER} h3[data-test-wu-panel-title]`).hasClass('wu-panel-title').hasText('Filters');
  });

  test('no title and no header block renders no header', async function (assert) {
    await render(hbs`<Woven::Panel>Body</Woven::Panel>`);

    assert.dom(HEADER).doesNotExist();
  });

  test('the header block replaces the title header', async function (assert) {
    await render(hbs`
      <Woven::Panel @title="Ignored">
        <:header><span data-test-own-head>Custom</span></:header>
        <:body>Body</:body>
      </Woven::Panel>
    `);

    assert.dom(`${HEADER} [data-test-own-head]`).hasText('Custom');
    assert.dom('[data-test-wu-panel-title]').doesNotExist();
    assert.dom(HEADER).exists({ count: 1 });
  });

  test('the default block renders in the body', async function (assert) {
    await render(hbs`<Woven::Panel @title="T"><p data-test-content>Text</p></Woven::Panel>`);

    assert.dom(BODY).hasClass('wu-panel-body');
    assert.dom(`${BODY} [data-test-content]`).hasText('Text');
  });

  test('the body block renders in the body', async function (assert) {
    await render(hbs`<Woven::Panel><:body><p data-test-content>Named</p></:body></Woven::Panel>`);

    assert.dom(`${BODY} [data-test-content]`).hasText('Named');
    assert.dom(BODY).exists({ count: 1 });
  });

  test('no body or default block renders no body', async function (assert) {
    await render(hbs`<Woven::Panel @title="T" />`);

    assert.dom(BODY).doesNotExist();
  });

  test('the footer block renders the footer, and none without it', async function (assert) {
    await render(hbs`
      <Woven::Panel>
        <:body>Body</:body>
        <:footer><button type="button" data-test-save>Save</button></:footer>
      </Woven::Panel>
    `);
    assert.dom(FOOTER).hasClass('wu-panel-footer');
    assert.dom(`${FOOTER} [data-test-save]`).hasText('Save');

    await render(hbs`<Woven::Panel>Body</Woven::Panel>`);
    assert.dom(FOOTER).doesNotExist();
  });

  test('header, body and footer render in order', async function (assert) {
    await render(hbs`
      <Woven::Panel @title="T"><:body>B</:body><:footer>F</:footer></Woven::Panel>
    `);

    const parts = [...document.querySelector(ROOT).children].map((el) => el.className);
    assert.deepEqual(parts, ['wu-panel-header', 'wu-panel-body', 'wu-panel-footer']);
  });

  test('compact, raised and interactive add no class', async function (assert) {
    await render(hbs`
      <Woven::Panel @compact={{true}} @raised={{true}} @interactive={{true}}>Body</Woven::Panel>
    `);

    assert.dom(ROOT).hasAttribute('class', 'wu-panel');
  });

  test('...attributes land on the panel', async function (assert) {
    await render(hbs`<Woven::Panel class="custom" data-test-x="1">Body</Woven::Panel>`);

    assert.dom(ROOT).hasClass('wu-panel').hasClass('custom').hasAttribute('data-test-x', '1');
  });
});
