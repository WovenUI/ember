import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import { formatCount } from './-count.js';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import didInsert from '@ember/render-modifiers/modifiers/did-insert';
import Icon from './icon.gjs';

// Kit has no pills or sizes: pills maps to boxed, size is ignored.
const VARIANT_CLASSES = { enclosed: 'card', pills: 'boxed' };

// `count` on a tab renders a badge grouped for `@locale`; give it to every tab of a set or to none.
/**
 * @component Woven::Tabs
 * Switches between views with a tab list and one panel, controlled or uncontrolled.
 *
 * Renders the kit `wu-tabs` with a `wu-tabs-list` of `wu-tabs-tab` buttons and, only when a default
 * block is given, one `wu-tabs-panel` yielded the active id. With `@activeTab` the caller owns the
 * state; without it the component starts on the first enabled tab and keeps its own. Arrow keys,
 * Home and End move between enabled tabs with a roving `tabindex`; horizontal arrows follow the
 * document direction. A tab `count` renders a kit `wu-badge` grouped for `@locale`; give it to
 * every tab of a set or to none.
 *
 * @renders wu-tabs, wu-tabs-list, wu-tabs-tab, wu-tabs-panel, wu-badge
 * @arg tabs {array} [[]] - Objects with `id`, `label` and optional `icon` (Phosphor name), `count` and `disabled`; omitted renders an empty list
 * @arg activeTab {string} - Controlled active id; omit for uncontrolled mode, which starts on the first enabled tab
 * @arg variant {underline | pills | enclosed} - Kit style: pills renders `boxed`, enclosed renders `card`; underline and other values render the default line
 * @arg vertical {boolean} [false] - Kit `vertical` modifier: tab list at the inline start; up and down arrows replace left and right
 * @arg locale {string} - Locale for the count badges; defaults to the browser language
 * @callback onChange (tabId, tab) - A tab was selected by click or keyboard; also fires in uncontrolled mode
 * @block default - Panel content in the kit `wu-tabs-panel`, yielded the active tab id; without it only the tab list renders and tabs carry no `aria-controls`
 * @block icon - Yielded each tab; replaces the Phosphor icon drawn from `tab.icon`
 * @attribute ...attributes - Lands on the `wu-tabs` root
 * @state aria-selected - "true" on the active tab and "false" on the others; only the active tab has `tabindex="0"`
 * @state aria-orientation - On the tab list: vertical with `@vertical`, else horizontal
 * @example hbs
 *   <Woven::Tabs @tabs={{this.unitTabs}} @activeTab={{this.activeUnitTab}} @onChange={{this.updateUnitTab}} as |tabId|>
 *     {{#if (eq tabId "overview")}}
 *       <Woven::Text @text="Unit 1204, Riverside Tower, currently leased." />
 *     {{else if (eq tabId "lease")}}
 *       <Woven::Text @text="Leased to Carlos Rivera, $8,500/month." />
 *     {{/if}}
 *   </Woven::Tabs>
 * @example hbs
 *   <Woven::Tabs @tabs={{this.plainTabs}} as |tabId|>
 *     <Woven::Text @text="Active: {{tabId}}" />
 *   </Woven::Tabs>
 * @example hbs
 *   <Woven::Tabs @tabs={{this.unitTabs}} @variant="pills" @activeTab={{this.activeUnitTab}} @onChange={{this.updateUnitTab}} />
 * @since 1.0.0
 */
export default class WovenTabsComponent extends Component {
  <template>
    {{! Block param is `tab`, safe (not an HTML element name). }}
    <div
      class={{this.classes}}
      data-test-wu-tabs
      {{didInsert this.registerRoot}}
      ...attributes
    >
      <div
        class="wu-tabs-list"
        role="tablist"
        aria-orientation={{if @vertical "vertical" "horizontal"}}
        {{on "keydown" this.handleKeydown}}
      >
        {{#each this.tabs key="id" as |tab|}}
          <button
            type="button"
            class="wu-tabs-tab"
            role="tab"
            id="{{this.rootId}}-tab-{{tab.id}}"
            aria-selected={{if tab.active "true" "false"}}
            aria-controls={{if (has-block) this.panelId}}
            disabled={{tab.disabled}}
            tabindex={{if tab.active "0" "-1"}}
            data-tab-id={{tab.id}}
            data-test-wu-tabs-trigger={{tab.id}}
            {{on "click" (fn this.selectTab tab)}}
          >
            {{#if (has-block "icon")}}
              {{yield tab to="icon"}}
            {{else if tab.icon}}
              <Icon @icon={{tab.icon}} aria-hidden="true" />
            {{/if}}
            <span>{{tab.label}}</span>
            {{#if tab.countLabel}}
              <span
                class="wu-badge"
                data-test-wu-tabs-count={{tab.id}}
              >{{tab.countLabel}}</span>
            {{/if}}
          </button>
        {{/each}}
      </div>

      {{#if (has-block)}}
        <div
          class="wu-tabs-panel"
          id={{this.panelId}}
          role="tabpanel"
          aria-labelledby="{{this.rootId}}-tab-{{this.currentTab}}"
          tabindex="0"
          data-test-wu-tabs-panel={{this.currentTab}}
        >
          {{yield this.currentTab}}
        </div>
      {{/if}}
    </div>
  </template>

  @tracked internalActiveTab = undefined;

  rootElement = null;

  // Controlled when @activeTab is passed, uncontrolled otherwise.
  get currentTab() {
    return this.args.activeTab !== undefined
      ? this.args.activeTab
      : (this.internalActiveTab ?? this.enabledTabs[0]?.id);
  }

  get enabledTabs() {
    return (this.args.tabs || []).filter((tab) => !tab.disabled);
  }

  get classes() {
    const parts = ['wu-tabs'];
    const variant = VARIANT_CLASSES[this.args.variant];
    if (variant) {
      parts.push(variant);
    }
    if (this.args.vertical) {
      parts.push('vertical');
    }
    return parts.join(' ');
  }

  get rootId() {
    return `wu-tabs-${guidFor(this)}`;
  }

  get panelId() {
    return `${this.rootId}-panel`;
  }

  get tabs() {
    return (this.args.tabs || []).map((tab) => ({
      ...tab,
      countLabel: formatCount(tab.count, this.args.locale),
      active: tab.id === this.currentTab,
    }));
  }

  @action
  registerRoot(element) {
    this.rootElement = element;
  }

  @action
  selectTab(tab) {
    if (tab.disabled) {
      /* istanbul ignore next: a disabled tab button cannot be clicked and keyboard moves skip it */
      return;
    }
    this.internalActiveTab = tab.id;
    this.args.onChange?.(tab.id, tab);
  }

  @action
  handleKeydown(event) {
    const enabled = this.enabledTabs;
    if (!enabled.length) {
      return;
    }

    // Horizontal arrows follow the reading direction.
    const rtl = document.documentElement.dir === 'rtl';
    const forwardKey = this.args.vertical
      ? 'ArrowDown'
      : rtl
        ? 'ArrowLeft'
        : 'ArrowRight';
    const backwardKey = this.args.vertical
      ? 'ArrowUp'
      : rtl
        ? 'ArrowRight'
        : 'ArrowLeft';

    if (![forwardKey, backwardKey, 'Home', 'End'].includes(event.key)) {
      return;
    }

    event.preventDefault();

    const currentIndex = enabled.findIndex((tab) => tab.id === this.currentTab);
    let nextIndex = currentIndex;

    if (event.key === forwardKey) {
      nextIndex = (currentIndex + 1) % enabled.length;
    } else if (event.key === backwardKey) {
      nextIndex = (currentIndex - 1 + enabled.length) % enabled.length;
    } else if (event.key === 'Home') {
      nextIndex = 0;
    } else if (event.key === 'End') {
      nextIndex = enabled.length - 1;
    }

    const nextTab = enabled[nextIndex];
    this.selectTab(nextTab);
    this.rootElement?.querySelector(`[data-tab-id="${nextTab.id}"]`)?.focus();
  }
}
