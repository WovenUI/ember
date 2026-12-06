import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, focus, settled, triggerKeyEvent } from '@ember/test-helpers';
import { hbs } from 'ember-cli-htmlbars';

const ROOT = '[data-test-wu-segmented]';

function item(id) {
  return `[data-test-wu-segmented-item="${id}"]`;
}

function input(id) {
  return `${item(id)} .wu-segmented-input`;
}

function checkedIds() {
  return [...document.querySelectorAll(`${ROOT} .wu-segmented-input`)]
    .filter((el) => el.checked)
    .map((el) => el.value);
}

module('Integration | Component | woven/segmented', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.options = [
      { id: 'day', label: 'Day' },
      { id: 'week', label: 'Week' },
      { id: 'month', label: 'Month' },
    ];
    this.calls = [];
    this.onChange = (...args) => this.calls.push(args);
  });

  hooks.afterEach(function () {
    document.documentElement.removeAttribute('dir');
  });

  test('single mode renders radios sharing one name in a radiogroup', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} />`);

    assert.dom(ROOT).hasAttribute('role', 'radiogroup');
    const inputs = [...document.querySelectorAll(`${ROOT} .wu-segmented-input`)];
    assert.strictEqual(inputs.length, 3);
    assert.true(inputs.every((el) => el.type === 'radio'), 'every segment is a radio');
    assert.strictEqual(new Set(inputs.map((el) => el.name)).size, 1, 'they share one name');
    assert.dom(item('day')).hasClass('wu-segmented-item');
    assert.dom(`${item('day')} .wu-segmented-label`).hasText('Day');
  });

  test('two instances get different names', async function (assert) {
    await render(hbs`
      <Woven::Segmented @options={{this.options}} data-test-a />
      <Woven::Segmented @options={{this.options}} data-test-b />
    `);

    const a = document.querySelector('[data-test-a] .wu-segmented-input').name;
    const b = document.querySelector('[data-test-b] .wu-segmented-input').name;
    assert.notStrictEqual(a, b);
  });

  test('options keyed by value work like options keyed by id', async function (assert) {
    this.byValue = [
      { value: 'x', label: 'X' },
      { value: 'y', label: 'Y' },
    ];
    await render(hbs`<Woven::Segmented @options={{this.byValue}} @onChange={{this.onChange}} />`);

    assert.dom(input('x')).hasValue('x');
    await click(input('y'));
    assert.strictEqual(this.calls[0][0], 'y');
  });

  test('uncontrolled mode starts on the first enabled option', async function (assert) {
    this.options = [
      { id: 'a', label: 'A', disabled: true },
      { id: 'b', label: 'B' },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} />`);

    assert.deepEqual(checkedIds(), ['b']);
  });

  test('uncontrolled mode keeps its own value after a click', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    await click(input('month'));

    assert.deepEqual(checkedIds(), ['month']);
    assert.strictEqual(this.calls.length, 1);
  });

  test('@value selects the matching segment and follows changes', async function (assert) {
    this.set('value', 'week');
    await render(hbs`<Woven::Segmented @options={{this.options}} @value={{this.value}} />`);
    assert.deepEqual(checkedIds(), ['week']);

    this.set('value', 'month');
    await settled();
    assert.deepEqual(checkedIds(), ['month']);
  });

  test('@onChange receives the id and the option in single mode', async function (assert) {
    await render(hbs`
      <Woven::Segmented @options={{this.options}} @value="day" @onChange={{this.onChange}} />
    `);

    await click(input('week'));

    assert.strictEqual(this.calls.length, 1);
    const [value, option] = this.calls[0];
    assert.strictEqual(value, 'week');
    assert.strictEqual(option.id, 'week');
    assert.strictEqual(option.label, 'Week');
  });

  test('a disabled option renders a disabled input and cannot be chosen', async function (assert) {
    this.options = [
      { id: 'a', label: 'A' },
      { id: 'b', label: 'B', disabled: true },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    assert.dom(input('b')).isDisabled();
    assert.dom(input('a')).isNotDisabled();
    await click(item('b'));
    assert.strictEqual(this.calls.length, 0);
    assert.deepEqual(checkedIds(), ['a']);
  });

  test('@multiple renders checkboxes in a group', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @multiple={{true}} />`);

    assert.dom(ROOT).hasAttribute('role', 'group');
    const inputs = [...document.querySelectorAll(`${ROOT} .wu-segmented-input`)];
    assert.true(inputs.every((el) => el.type === 'checkbox'), 'every segment is a checkbox');
  });

  test('multiple mode checks every id in the array value', async function (assert) {
    this.value = ['day', 'month'];
    await render(hbs`
      <Woven::Segmented @options={{this.options}} @multiple={{true}} @value={{this.value}} />
    `);

    assert.deepEqual(checkedIds(), ['day', 'month']);
  });

  test('multiple mode without an array value starts with nothing checked', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @multiple={{true}} @value="day" />`);
    assert.deepEqual(checkedIds(), []);

    await render(hbs`<Woven::Segmented @options={{this.options}} @multiple={{true}} />`);
    assert.deepEqual(checkedIds(), []);
  });

  test('multiple mode reports the next array, adding and removing', async function (assert) {
    this.set('value', ['day']);
    this.onChange = (next, option) => {
      this.calls.push([next, option.id]);
      this.set('value', next);
    };
    await render(hbs`
      <Woven::Segmented
        @options={{this.options}}
        @multiple={{true}}
        @value={{this.value}}
        @onChange={{this.onChange}}
      />
    `);

    await click(input('week'));
    assert.deepEqual(this.calls[0], [['day', 'week'], 'week']);
    assert.deepEqual(checkedIds(), ['day', 'week']);

    await click(input('day'));
    assert.deepEqual(this.calls[1], [['week'], 'day']);
    assert.deepEqual(checkedIds(), ['week']);
  });

  test('ArrowRight and ArrowLeft move the value and focus, wrapping', async function (assert) {
    await render(hbs`
      <Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />
    `);

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowRight');
    assert.deepEqual(checkedIds(), ['week']);
    assert.strictEqual(document.activeElement, document.querySelector(input('week')));

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowLeft');
    await triggerKeyEvent(ROOT, 'keydown', 'ArrowLeft');
    assert.deepEqual(checkedIds(), ['month'], 'ArrowLeft wraps to the end');
    assert.strictEqual(document.activeElement, document.querySelector(input('month')));

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowRight');
    assert.deepEqual(checkedIds(), ['day'], 'ArrowRight wraps to the start');
    assert.deepEqual(this.calls.map(([value]) => value), ['week', 'day', 'month', 'day']);
  });

  test('Home and End jump to the first and last enabled segment', async function (assert) {
    this.options = [
      { id: 'a', label: 'A', disabled: true },
      { id: 'b', label: 'B' },
      { id: 'c', label: 'C' },
      { id: 'd', label: 'D', disabled: true },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(ROOT, 'keydown', 'End');
    assert.deepEqual(checkedIds(), ['c']);
    await triggerKeyEvent(ROOT, 'keydown', 'Home');
    assert.deepEqual(checkedIds(), ['b']);
  });

  test('arrows skip disabled segments', async function (assert) {
    this.options = [
      { id: 'a', label: 'A' },
      { id: 'b', label: 'B', disabled: true },
      { id: 'c', label: 'C' },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowRight');

    assert.deepEqual(checkedIds(), ['c']);
    assert.deepEqual(this.calls.map(([value]) => value), ['c']);
  });

  test('arrows follow the reading direction in RTL', async function (assert) {
    document.documentElement.setAttribute('dir', 'rtl');
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowLeft');
    assert.deepEqual(checkedIds(), ['week'], 'ArrowLeft moves forward');

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowRight');
    assert.deepEqual(checkedIds(), ['day'], 'ArrowRight moves back');
  });

  test('other keys do nothing', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @onChange={{this.onChange}} />`);

    await triggerKeyEvent(ROOT, 'keydown', 'ArrowDown');
    await triggerKeyEvent(ROOT, 'keydown', 'A');

    assert.deepEqual(checkedIds(), ['day']);
    assert.strictEqual(this.calls.length, 0);
  });

  test('multiple mode arrows move focus only', async function (assert) {
    await render(hbs`
      <Woven::Segmented @options={{this.options}} @multiple={{true}} @onChange={{this.onChange}} />
    `);

    await focus(input('day'));
    await triggerKeyEvent(input('day'), 'keydown', 'ArrowRight');

    assert.strictEqual(document.activeElement, document.querySelector(input('week')));
    assert.strictEqual(this.calls.length, 0, 'no value change');
    assert.deepEqual(checkedIds(), []);

    await triggerKeyEvent(input('week'), 'keydown', 'End');
    assert.strictEqual(document.activeElement, document.querySelector(input('month')));
  });

  test('@iconOnly hides labels visually and adds a title', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @iconOnly={{true}} />`);
    assert.dom(`${item('day')} .wu-segmented-label`).hasClass('sr-only');
    assert.dom(item('day')).hasAttribute('title', 'Day');

    await render(hbs`<Woven::Segmented @options={{this.options}} />`);
    assert.dom(`${item('day')} .wu-segmented-label`).doesNotHaveClass('sr-only');
    assert.dom(item('day')).doesNotHaveAttribute('title');
  });

  test('without @fill it sizes to content under a flex parent; @fill stretches it', async function (assert) {
    await render(hbs`
      <div style="display: flex; flex-direction: column; inline-size: 600px">
        <Woven::Segmented @options={{this.options}} data-test-auto />
        <Woven::Segmented @options={{this.options}} @fill={{true}} data-test-fill />
      </div>
    `);

    const auto = document.querySelector('[data-test-auto]').offsetWidth;
    const fill = document.querySelector('[data-test-fill]').offsetWidth;
    assert.ok(auto < 600, `the default is content width (${auto}px)`);
    assert.strictEqual(fill, 600, 'fill takes the full width');
  });

  test('@fill adds w-full, otherwise self-start', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @fill={{true}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-segmented w-full');

    await render(hbs`<Woven::Segmented @options={{this.options}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-segmented self-start');
  });

  test('@fit={{true}} adds the kit fit modifier', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @fit={{true}} />`);
    assert.dom(ROOT).hasAttribute('class', 'wu-segmented fit self-start');
  });

  test('@fit={{false}} or no @fit leaves the kit fit modifier off', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} @fit={{false}} />`);
    assert.dom(ROOT).doesNotHaveClass('fit');

    await render(hbs`<Woven::Segmented @options={{this.options}} />`);
    assert.dom(ROOT).doesNotHaveClass('fit');
  });

  test('segments share equal widths by default; @fit sizes each to its label', async function (assert) {
    this.uneven = [
      { id: 'all', label: 'All' },
      { id: 'archived', label: 'Archived listings' },
    ];
    await render(hbs`
      <Woven::Segmented @options={{this.uneven}} data-test-equal />
      <Woven::Segmented @options={{this.uneven}} @fit={{true}} data-test-fit />
    `);

    const widths = (selector) =>
      [...document.querySelectorAll(`${selector} .wu-segmented-item`)].map(
        (el) => el.getBoundingClientRect().width,
      );
    const [equalA, equalB] = widths('[data-test-equal]');
    const [fitA, fitB] = widths('[data-test-fit]');
    assert.strictEqual(equalA, equalB, 'default segments are equal');
    assert.ok(fitA < fitB, `fit segments follow their labels (${fitA}px, ${fitB}px)`);
  });

  test('sizes fold into sm and lg, and md or unknown render the default', async function (assert) {
    const cases = { xs: 'sm', sm: 'sm', lg: 'lg', xl: 'lg' };
    for (const [size, modifier] of Object.entries(cases)) {
      this.set('size', size);
      await render(hbs`<Woven::Segmented @options={{this.options}} @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', `wu-segmented ${modifier} self-start`, `${size} renders ${modifier}`);
    }
    for (const size of ['md', 'huge']) {
      this.set('size', size);
      await render(hbs`<Woven::Segmented @options={{this.options}} @size={{this.size}} />`);
      assert.dom(ROOT).hasAttribute('class', 'wu-segmented self-start', `${size} renders the default`);
    }
  });

  test('an option icon renders a Phosphor icon in the icon span', async function (assert) {
    this.options = [
      { id: 'list', label: 'List', icon: 'list' },
      { id: 'grid', label: 'Grid' },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} />`);

    assert.dom(`${item('list')} .wu-segmented-icon[aria-hidden="true"] i.ph.ph-list`).exists();
    assert.dom(`${item('grid')} .wu-segmented-icon`).doesNotExist();
  });

  test('the icon block yields the option and replaces the Phosphor icon', async function (assert) {
    this.options = [{ id: 'list', label: 'List', icon: 'list' }];
    await render(hbs`
      <Woven::Segmented @options={{this.options}}>
        <:icon as |option|><b data-test-own-icon>{{option.id}}</b></:icon>
      </Woven::Segmented>
    `);

    assert.dom(`${item('list')} .wu-segmented-icon [data-test-own-icon]`).hasText('list');
    assert.dom(`${item('list')} i.ph`).doesNotExist();
  });

  test('an option count renders a badge grouped for @locale', async function (assert) {
    this.options = [
      { id: 'open', label: 'Open', count: 1234 },
      { id: 'done', label: 'Done', count: 0 },
      { id: 'all', label: 'All' },
    ];
    await render(hbs`<Woven::Segmented @options={{this.options}} @locale="en-US" />`);

    assert.dom('[data-test-wu-segmented-count="open"]').hasClass('wu-badge').hasText('1,234');
    assert.dom('[data-test-wu-segmented-count="done"]').hasText('0', 'a zero count still renders');
    assert.dom('[data-test-wu-segmented-count="all"]').doesNotExist();

    await render(hbs`<Woven::Segmented @options={{this.options}} @locale="de-DE" />`);
    assert.dom('[data-test-wu-segmented-count="open"]').hasText('1.234');
  });

  test('no options render an empty group that ignores keys', async function (assert) {
    await render(hbs`<Woven::Segmented @onChange={{this.onChange}} />`);

    assert.dom(ROOT).exists();
    assert.dom('.wu-segmented-item').doesNotExist();
    await triggerKeyEvent(ROOT, 'keydown', 'ArrowRight');
    assert.strictEqual(this.calls.length, 0);
  });

  test('...attributes land on the root', async function (assert) {
    await render(hbs`<Woven::Segmented @options={{this.options}} class="custom" data-test-x="1" aria-label="View" />`);

    assert.dom(ROOT).hasClass('wu-segmented').hasClass('custom').hasAttribute('data-test-x', '1');
    assert.dom(ROOT).hasAttribute('aria-label', 'View');
  });
});
