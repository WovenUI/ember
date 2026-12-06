import Controller from '@ember/controller';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { NAV_SECTIONS } from '../nav.js';

const PAGES = NAV_SECTIONS.flatMap((group) => group.items);

// Docs shell: the sidebar groups, the current page and its previous and next pages.
export default class WovenController extends Controller {
  @service router;

  navSections = NAV_SECTIONS;

  // Template helper: the kit marks the current link with aria-current, which LinkTo does not set.
  isCurrent = (route) => this.router.isActive(route);

  get pageIndex() {
    const name = this.router.currentRouteName ?? '';
    return PAGES.findIndex(({ route }) => name === route || name.startsWith(`${route}.`));
  }

  get previousPage() {
    return this.pageIndex > 0 ? PAGES[this.pageIndex - 1] : null;
  }

  get nextPage() {
    const index = this.pageIndex;
    return index >= 0 && index < PAGES.length - 1 ? PAGES[index + 1] : null;
  }

  // Below the wide breakpoint the page list is a disclosure; a chosen page folds it again.
  @action
  closeNav(event) {
    const nav = event.target.closest('details.docs-nav');
    if (nav) nav.open = false;
  }
}
