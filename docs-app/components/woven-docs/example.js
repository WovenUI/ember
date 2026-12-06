import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
// Expressive Code CSS and copy-button script, once for every listing (scripts/highlight.mjs).
import 'virtual:highlight/styles.css';
import 'virtual:highlight/script.js';

const LAYOUTS = ['row', 'stack', 'block'];

// One file per example: the module is the preview, its highlighted source is the code.
const key = (path) => path.slice('../../examples/'.length).replace(/\.\w+$/, '');
const index = (modules) =>
  Object.fromEntries(Object.entries(modules).map(([path, value]) => [key(path), value]));
const modules = index(import.meta.glob('../../examples/**/*.gjs', { eager: true }));
const sources = index(
  import.meta.glob('../../examples/**/*.{gjs,scss,css,handlebars,html}', {
    eager: true,
    query: '?highlight',
    import: 'default',
  }),
);

// Live preview followed by its invocation snippet; not part of the shipped kit.
export default class WovenDocsExampleComponent extends Component {
  // Non-gjs example files (styles, markup) have no module; the block stays the preview.
  get preview() {
    return modules[this.args.example]?.default;
  }

  // Build-time Expressive Code markup of the example file.
  get listing() {
    const html = sources[this.args.example];
    return html ? htmlSafe(html) : undefined;
  }

  get code() {
    return this.listing ?? this.args.code;
  }

  get previewClasses() {
    const parts = ['woven-example__preview'];
    const layout = LAYOUTS.includes(this.args.layout) ? this.args.layout : 'row';
    parts.push(`m-${layout}`);
    if (this.code) {
      parts.push('has-code');
    }
    return parts.join(' ');
  }
}
