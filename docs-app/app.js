import Application from '@ember/application';
import Resolver from 'ember-resolver';
import compatModules from '@embroider/virtual/compat-modules';
import { getComponentTemplate, setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';
import config from './config/environment';
import Router from './router';
import TrailingHistoryLocation from './locations/trailing-history';
// Woven::Icon renders Phosphor font classes; the host app loads the font, as the README says.
import '@phosphor-icons/web/regular';

const { modulePrefix } = config;
const name = (path) => `${modulePrefix}/${path.slice(2).replace(/\.(js|hbs)$/, '')}`;

const modules = {};
const sources = import.meta.glob(
  ['./{controllers,routes,services,templates}/**/*.{js,hbs}', './components/**/*.js'],
  { eager: true },
);
for (const [path, module] of Object.entries(sources)) {
  modules[name(path)] = module;
}

// A page component is the route template of the woven route with its file name (Ember 6.3+).
const pages = import.meta.glob('./pages/**/*.gjs', { eager: true });
// The landing page is the template of the top-level index route at /ember/.
for (const [path, module] of Object.entries(pages)) {
  const page = path.slice(8, -4);
  modules[`${modulePrefix}/templates/${page === 'landing' ? 'index' : `woven/${page}`}`] = module;
}

// Pair each component template with its class, or a template-only component.
const componentTemplates = import.meta.glob('./components/**/*.hbs', { eager: true });
for (const [path, { default: template }] of Object.entries(componentTemplates)) {
  const key = name(path);
  const component = modules[key]?.default ?? templateOnly();
  if (!getComponentTemplate(component)) setComponentTemplate(template, component);
  modules[key] = { default: component };
}

export default class App extends Application {
  modulePrefix = modulePrefix;
  rootElement = '#app';
  Resolver = Resolver.withModules({
    ...compatModules,
    ...modules,
    [`${modulePrefix}/config/environment`]: { default: config },
    [`${modulePrefix}/router`]: { default: Router },
    [`${modulePrefix}/locations/trailing-history`]: { default: TrailingHistoryLocation },
  });
}
