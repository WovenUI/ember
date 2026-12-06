import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, fillIn, select, blur, settled } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const LABEL = '.wu-field-label';
const RAISED_TOP = 4;

// Reads the label offset after jumping any running transition to its end.
function labelTop(root) {
  const label = root.querySelector(LABEL);
  getComputedStyle(label).insetBlockStart;
  label.getAnimations().forEach((animation) => animation.finish());
  return parseFloat(getComputedStyle(label).insetBlockStart);
}

module('Integration | Component | woven/field floating label', function (hooks) {
  setupRenderingTest(hooks);

  test('@placeholder without @label renders a label wired to the control', async function (assert) {
    await render(hbs`
      <Woven::Field @placeholder="Property name"><Woven::Input /></Woven::Field>
    `);

    const input = this.element.querySelector('input');
    assert.dom('[data-test-wu-field]').hasClass('floating');
    assert.dom(LABEL).exists({ count: 1 }, 'one label, the floating one');
    assert.dom(LABEL).hasTagName('label');
    assert.dom(LABEL).hasText('Property name');
    assert.ok(input.id, 'the control gets an id');
    assert.dom(LABEL).hasAttribute('for', input.id);
    assert.dom('input').hasAttribute('placeholder', ' ');
  });

  test('@label keeps the static label', async function (assert) {
    await render(hbs`
      <Woven::Field @label="Name" @placeholder="Ignored"><Woven::Input @placeholder="Jane" /></Woven::Field>
    `);

    assert.dom(LABEL).hasText('Name');
    assert.dom('[data-test-wu-field]').doesNotHaveClass('floating');
    assert.dom('input').hasAttribute('placeholder', 'Jane');
  });

  test('the label floats once the control has a value', async function (assert) {
    await render(hbs`
      <Woven::Field @placeholder="Property name"><Woven::Input /></Woven::Field>
    `);

    const resting = labelTop(this.element);
    assert.ok(resting > RAISED_TOP, 'the empty label rests inside the control');

    await fillIn('input', 'Marina Tower');
    await blur('input');
    assert.strictEqual(labelTop(this.element), RAISED_TOP, 'it stays one space step below the top edge after blur');

    await fillIn('input', '');
    await blur('input');
    assert.strictEqual(labelTop(this.element), resting, 'clearing drops it back');
  });

  test('a select raises the label once a real option is chosen', async function (assert) {
    this.options = [
      { value: 'villa', label: 'Villa' },
      { value: 'flat', label: 'Flat' },
    ];
    await render(hbs`
      <Woven::Field @placeholder="Kind" as |f|>
        <Woven::Select @options={{this.options}} @placeholder={{f.placeholder}} />
      </Woven::Field>
    `);

    const control = this.element.querySelector('select');
    assert.dom(LABEL).hasAttribute('for', control.id);
    assert.ok(labelTop(this.element) > RAISED_TOP, 'the empty placeholder option keeps it resting');

    await select('select', 'flat');
    await blur('select');
    assert.strictEqual(labelTop(this.element), RAISED_TOP, 'a chosen option raises it');
  });

  test('a textarea gets the floating label', async function (assert) {
    await render(hbs`
      <Woven::Field @placeholder="Notes"><Woven::Textarea /></Woven::Field>
    `);

    const control = this.element.querySelector('textarea');
    assert.dom(LABEL).hasAttribute('for', control.id);
    assert.dom('textarea').hasAttribute('placeholder', ' ');
  });

  test('the label follows a value set in code on every native control', async function (assert) {
    this.text = '';
    this.notes = '';
    this.code = '';
    this.kind = undefined;
    this.options = [
      { value: 'villa', label: 'Villa' },
      { value: 'flat', label: 'Flat' },
    ];
    await render(hbs`
      <Woven::Field @placeholder="Name" data-test-text><Woven::Input @value={{this.text}} /></Woven::Field>
      <Woven::Field @placeholder="Notes" data-test-notes><Woven::Textarea @value={{this.notes}} /></Woven::Field>
      <Woven::Field @placeholder="Code" data-test-code><Woven::Input @prefixIcon="#" @value={{this.code}} /></Woven::Field>
      <Woven::Field @placeholder="Kind" data-test-kind as |f|>
        <Woven::Select @options={{this.options}} @value={{this.kind}} @placeholder={{f.placeholder}} />
      </Woven::Field>
    `);
    const fields = ['[data-test-text]', '[data-test-notes]', '[data-test-code]', '[data-test-kind]'];
    const top = (field) => labelTop(this.element.querySelector(field));
    const resting = Object.fromEntries(fields.map((field) => [field, top(field)]));
    fields.forEach((field) => assert.ok(resting[field] > RAISED_TOP, `${field} starts resting`));

    this.setProperties({ text: 'Jane', notes: 'Corner unit', code: '204', kind: 'flat' });
    await settled();
    fields.forEach((field) => assert.strictEqual(top(field), RAISED_TOP, `${field} raises for the filled value`));

    this.setProperties({ text: '', notes: '', code: '', kind: undefined });
    await settled();
    fields.forEach((field) => assert.strictEqual(top(field), resting[field], `${field} drops for the cleared value`));
  });

  test('an autocomplete filter input gets the floating label', async function (assert) {
    this.items = [{ id: '1', name: 'Bay Tower' }];
    await render(hbs`
      <Woven::Field @placeholder="Building" as |f|>
        <Woven::Autocomplete @options={{this.items}} @placeholder={{f.placeholder}} />
      </Woven::Field>
    `);

    const control = this.element.querySelector(
      '[data-test-wu-dropdown-filter]',
    );
    assert.dom(LABEL).hasAttribute('for', control.id);
    assert.dom(control).hasAttribute('placeholder', ' ');
  });
});
