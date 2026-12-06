/**
 * Publish config: rollup reads this file. The Vite test and docs build reads babel.test.config.cjs.
 * .gjs files reach babel already turned into precompileTemplate calls by addon.gjs() (content-tag).
 */
module.exports = {
  plugins: [
    '@embroider/addon-dev/template-colocation-plugin',
    [
      'babel-plugin-ember-template-compilation',
      {
        targetFormat: 'hbs',
        transforms: [],
      },
    ],
    [
      'module:decorator-transforms',
      {
        runtime: { import: 'decorator-transforms/runtime' },
      },
    ],
  ],
  generatorOpts: { compact: false },
};
