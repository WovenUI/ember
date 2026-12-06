import { babel } from '@rollup/plugin-babel';
import { Addon } from '@embroider/addon-dev/rollup';

const addon = new Addon({ srcDir: 'src', destDir: 'dist' });

export default {
  output: addon.output(),

  plugins: [
    // .gjs, .hbs and .ts sources are added by the plugin and emitted under .js names.
    addon.publicEntrypoints(['**/*.js']),

    // Re-exported into the consuming app's namespace, so <Woven::Button />,
    // {{anchor}} and @service notifications resolve with no import.
    // Matches built .js names, so a .gjs component is re-exported like a .js one.
    addon.appReexports(
      [
        'components/**/*.js',
        'services/**/*.js',
        'modifiers/**/*.js',
        'helpers/**/*.js',
      ],
      {
        // Leading dash marks a kit-private module: importable by path, never resolvable
        // as a component.
        exclude: ['components/**/-*.js'],
        // Imported flat (@wovenui/ember/components/button), resolved in the app under woven/.
        mapFilename: (name) => name.replace(/^components\//, 'components/woven/'),
      },
    ),

    addon.hbs(),
    addon.gjs(),
    addon.dependencies(),

    babel({
      extensions: ['.js', '.gjs'],
      babelHelpers: 'inline',
      configFile: './babel.publish.config.cjs',
    }),

    addon.keepAssets(['**/*.css', '**/*.scss']),
    addon.clean(),
  ],
};
