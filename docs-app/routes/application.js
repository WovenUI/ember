import Route from '@ember/routing/route';
import { service } from '@ember/service';
import { schedule } from '@ember/runloop';

// A new page opens at the top, or at its URL hash; query-param-only changes keep the scroll.
export default class ApplicationRoute extends Route {
  @service router;

  constructor() {
    super(...arguments);
    this.router.on('routeDidChange', (transition) => {
      const { from, to } = transition;
      if (from && to && from.name === to.name && JSON.stringify(from.params) === JSON.stringify(to.params)) return;
      schedule('afterRender', () => {
        const id = decodeURIComponent(window.location.hash.slice(1));
        const target = id && document.getElementById(id);
        if (target) target.scrollIntoView();
        else window.scrollTo(0, 0);
      });
    });
  }
}
