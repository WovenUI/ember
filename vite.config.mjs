import { existsSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { defineConfig } from 'vite';
import { extensions, ember, classicEmberSupport } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';
import istanbul from 'vite-plugin-istanbul';

// The test build: `pnpm test` builds with --mode=development, `pnpm test:coverage` with --mode=coverage.
export default defineConfig(({ mode }) => {
  const coverage = mode === 'coverage';

  return {
    // A fresh object per config load: @embroider/vite appends its optimizer plugins in place, and without one a server restart appends them twice.
    optimizeDeps: {},
    resolve: {
      alias: [
        {
          // This package is the app here, so Embroider skips its own app-js; resolve Woven:: through the same re-exports a host app gets.
          find: /^@embroider\/virtual\/components\/woven\/(.*)$/,
          replacement: resolve(import.meta.dirname, 'dist/_app_/components/woven/$1.js'),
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
      // Always on: @ember/render-modifiers and ember-table are v1 addons.
      classicEmberSupport(),
      ember(),
      babel({
        babelHelpers: 'inline',
        extensions,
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
      outDir: 'dist-tests',
      rollupOptions: {
        input: { tests: 'tests/index.html' },
      },
    },
  };
});
