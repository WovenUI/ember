import { readFileSync } from 'node:fs';

// pnpm-workspace.yaml pins ember-source through overrides, so each scenario rewrites that pin too.
const workspace = readFileSync(new URL('./pnpm-workspace.yaml', import.meta.url), 'utf8');
const pinFiles = (range) => ({
  'pnpm-workspace.yaml': workspace.replace(/^(\s*ember-source:).*$/m, `$1 ${JSON.stringify(range)}`),
});

export default {
  scenarios: [
    {
      name: 'ember-lts-6.4',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@~6.4.0',
        },
      },
      files: pinFiles('~6.4.0'),
    },
    {
      name: 'ember-lts-6.8',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@~6.8.0',
        },
      },
      files: pinFiles('~6.8.0'),
    },
    {
      name: 'ember-lts-6.12',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@~6.12.0',
        },
      },
      files: pinFiles('~6.12.0'),
    },
    {
      name: 'ember-7.4',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@~7.4.1',
        },
      },
      files: pinFiles('~7.4.1'),
    },
    {
      name: 'ember-release',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@latest',
        },
      },
      files: pinFiles('latest'),
    },
    {
      name: 'ember-beta',
      npm: {
        devDependencies: {
          'ember-source': 'npm:ember-source@beta',
        },
      },
      files: pinFiles('beta'),
    },
  ],
};
