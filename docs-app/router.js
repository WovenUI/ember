import EmberRouter from '@ember/routing/router';
import config from './config/environment';

export default class Router extends EmberRouter {
  location = config.locationType;
  rootURL = config.rootURL;
}

// The landing page is the index route at /ember/; the docs sit under /ember/docs/ and keep the route names woven.*.
Router.map(function () {
  this.route('woven', { path: '/docs' }, function () {
    this.route('internals');
    this.route('shell');
    this.route('typography');
    this.route('utilities');
    this.route('table');
    this.route('code');
    this.route('button');
    this.route('badge');
    this.route('tag');
    this.route('avatar');
    this.route('indicators');
    this.route('divider');
    this.route('input');
    this.route('checkbox');
    this.route('field');
    this.route('form');
    this.route('card');
    this.route('panel');
    this.route('list');
    this.route('page-header');
    // The child route gives the recipe's link column a dynamic segment to target.
    this.route('recipes', function () {
      this.route('record', { path: '/:record' });
    });
    this.route('accordion');
    this.route('tabs');
    this.route('segmented');
    this.route('breadcrumb');
    this.route('pagination');
    this.route('alert');
    this.route('progress');
    this.route('empty-state');
    this.route('timeline');
    this.route('dropdown');
    this.route('popover');
    this.route('tooltip');
    this.route('modal');
    this.route('confirm');
    this.route('drawer');
  });
  // Old /ember/<page> URLs move to /ember/docs/<page>.
  this.route('legacy', { path: '/*path' });
});
