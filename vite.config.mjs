import { existsSync, readFileSync } from 'node:fs';
import { relative, resolve } from 'node:path';
import { defineConfig } from 'vite';
import { extensions, ember, classicEmberSupport } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';
import istanbul from 'vite-plugin-istanbul';
import { highlight } from './scripts/highlight.mjs';

export default defineConfig(({ command, mode }) => {
  // `pnpm test` builds with --mode=development, `pnpm test:coverage` with --mode=coverage; every other build is the docs app.
  const coverage = mode === 'coverage';
  const tests = command === 'build' && (mode === 'development' || coverage);

  return {
    base: tests ? '/' : '/ember/',
    // The docs shell imports the main site's logo and icons from ../../landing/src.
    server: { fs: { allow: [import.meta.dirname, resolve(import.meta.dirname, '../../landing/src')] } },
    // Embroider compiles TypeScript with babel; the main site's TypeScript modules go through Vite's oxc instead.
    oxc: { include: /\/landing\/src\/.*\.ts$/ },
    // A fresh object per config load: @embroider/vite appends its optimizer plugins in place, and without one a server restart appends them twice.
    optimizeDeps: {},
    // Generated llms files live in docs-app/public and are copied to the docs build as is.
    publicDir: resolve(import.meta.dirname, 'docs-app/public'),
    resolve: {
      // Docs components live outside the compat app tree, so point their template imports at docs-app.
      alias: [
        {
          // This package is the app here, so Embroider skips its own app-js; resolve Woven:: through the same re-exports a host app gets.
          find: /^@embroider\/virtual\/components\/woven\/(.*)$/,
          replacement: resolve(import.meta.dirname, 'dist/_app_/components/woven/$1.js'),
        },
        {
          find: /^@embroider\/virtual\/components\/woven-docs\/(.*)$/,
          replacement: resolve(import.meta.dirname, 'docs-app/components/woven-docs/$1'),
        },
        {
          find: /^@embroider\/virtual\/components\/site\/(.*)$/,
          replacement: resolve(import.meta.dirname, 'docs-app/components/site/$1.gjs'),
        },
      ],
    },
    plugins: [
      coverage && {
        // Hands the rollup maps of dist/ to istanbul, so coverage points at src/.
        name: 'dist-source-maps',
        enforce: 'pre',
        load(id) {
          const map = `${id}.map`;
          if (id.includes('/ember/dist/') && existsSync(map)) {
            return { code: readFileSync(id, 'utf8'), map: readFileSync(map, 'utf8') };
          }
        },
      },
      // Code listings of the docs, rendered with Expressive Code at build time.
      !tests && highlight(),
      command === 'build' &&
        !tests && {
          // The template compiler names each template by its absolute file path; ship it relative to the project.
          name: 'relative-template-module-names',
          renderChunk(code) {
            return code.replace(
              /(\bmoduleName"?:\s*)(["'`])(\/[^"'`]*)\2/g,
              (match, key, quote, file) => `${key}${quote}${relative(import.meta.dirname, file)}${quote}`,
            );
          },
        },
      // Always on: @ember/render-modifiers and ember-table are v1 addons.
      classicEmberSupport(),
      ember(),
      babel({
        babelHelpers: 'inline',
        extensions,
        // Main site modules the docs import are compiled by Vite's oxc (see oxc above).
        exclude: [resolve(import.meta.dirname, '../../landing/src/**')],
        // babel.publish.config.cjs stays the rollup publish config.
        configFile: resolve(import.meta.dirname, 'babel.test.config.cjs'),
        // dist-source-maps supplies the dist/ maps; babel reading them too maps twice.
        inputSourceMap: !coverage,
      }),
      coverage &&
        istanbul({
          // Tests load the kit from dist/ (package exports); the report maps it back to src/.
          include: ['dist/**'],
          exclude: ['dist/_app_/**', 'dist/-embroider-*'],
          forceBuildInstrument: true,
          requireEnv: false,
        }),
    ],
    build: {
      outDir: tests ? 'dist-tests' : 'dist-docs',
      rollupOptions: {
        input: tests ? { tests: 'tests/index.html' } : { docs: 'index.html' },
      },
    },
  };
});
