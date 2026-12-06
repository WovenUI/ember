import Application from '@ember/application';
import EmberRouter from '@ember/routing/router';
import Resolver from 'ember-resolver';
import compatModules from '@embroider/virtual/compat-modules';
import * as QUnit from 'qunit';
import { setApplication } from '@ember/test-helpers';
import { setup } from 'qunit-dom';
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit';
import { setTesting } from '@embroider/macros';

const modulePrefix = '@wovenui/ember';

class Router extends EmberRouter {
  location = 'none';
  rootURL = '/';
}

// Routes the link tests point at.
Router.map(function () {
  this.route('woven', function () {
    this.route('page-header');
  });
  this.route('leases', function () {
    this.route('detail', { path: '/:lease_id' });
  });
  this.route('properties', function () {
    this.route('unit', { path: '/:area_id/unit/:unit_id' });
  });
});

class TestApp extends Application {
  modulePrefix = modulePrefix;
  Resolver = Resolver.withModules({
    [`${modulePrefix}/router`]: { default: Router },
    ...compatModules,
  });
}

export function start() {
  setTesting(true);
  setApplication(
    TestApp.create({
      autoboot: false,
      rootElement: '#ember-testing',
    }),
  );
  setup(QUnit.assert);
  setupEmberOnerrorValidation();
  if (import.meta.env.MODE === 'coverage') {
    globalThis.Testem.afterTests((_config, _data, done) => {
      fetch('/__coverage__', { method: 'POST', body: JSON.stringify(globalThis.__coverage__) }).finally(done);
    });
  }
  qunitStart();
}
