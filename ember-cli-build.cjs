'use strict';

const EmberApp = require('ember-cli/lib/broccoli/ember-app');
const { compatBuild } = require('@embroider/compat');

module.exports = async function (defaults) {
  const { buildOnce } = await import('@embroider/vite');
  // Build the root as the test app, not as a dummy app that lists this addon as its own engine.
  defaults.project.pkg = { ...defaults.project.pkg, keywords: [] };
  let app = new EmberApp(defaults, { 'ember-test-selectors': { strip: false } });
  return compatBuild(app, buildOnce);
};
