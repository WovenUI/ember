import Route from '@ember/routing/route';
import { service } from '@ember/service';

// Catch-all: a docs page under its old URL moves to /docs/; anything else goes to the docs overview.
export default class LegacyRoute extends Route {
  @service router;

  beforeModel(transition) {
    const path = String(transition.to.params.path ?? '').replace(/\/+$/, '');
    const target = path && !path.startsWith('docs/') && this.router.recognize(`${this.router.rootURL}docs/${path}`);
    if (target && target.name !== 'legacy') {
      this.router.replaceWith(`/docs/${path}`);
    } else {
      this.router.replaceWith('woven.index');
    }
  }
}
