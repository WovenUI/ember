// Contract coverage gate (CONVENTIONS.md). Every documented component needs a test
// file that names each of its args, callbacks and blocks. Usage: node scripts/check-coverage.mjs
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const DOCS = join(root, 'docs-app/generated/components.json');
const TESTS = join(root, 'tests/integration/components');

// Parts tested inside their parent: invocation name to the parent test file name (without -test.js).
// The part's own test file is used when it exists.
const EXCEPTIONS = {
  'Woven::ButtonInner': 'button',
  'Woven::StatInner': 'stat',
  'Woven::InputControl': 'input',
  'Woven::DataTableOptions': 'data-table',
  'Woven::ListItem': 'list',
  'Woven::TimelineItem': 'timeline',
  'Woven::InfoRow': 'desc-list',
  'Woven::SidebarLink': 'sidebar',
  'Woven::Cell::Empty': 'data-table',
  'Woven::Cell::Link': 'data-table',
  'Woven::Cell::Muted': 'data-table',
  'Woven::Cell::Number': 'data-table',
  'Woven::Cell::Person': 'data-table',
  'Woven::Cell::Tag': 'data-table',
  'Woven::Cell::Text': 'data-table',
  'Woven::DataTable::StackedLabel': 'data-table',
};

if (!existsSync(DOCS)) {
  console.error(`Missing ${relative(root, DOCS)}. Run: node scripts/build-docs.mjs`);
  process.exit(1);
}

const dasherize = (s) => s.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase();
const escape = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const has = (text, pattern) => new RegExp(pattern).test(text);

const components = JSON.parse(readFileSync(DOCS, 'utf8')).components.filter((c) => c.kind === 'component');
const misses = [];
const counts = { components: 0, args: 0, callbacks: 0, blocks: 0 };

for (const c of components) {
  const own = join(TESTS, `${dasherize(c.name.split('::').pop())}-test.js`);
  const file = existsSync(own) || !EXCEPTIONS[c.name] ? own : join(TESTS, `${EXCEPTIONS[c.name]}-test.js`);
  const rel = relative(root, file);
  if (!existsSync(file)) {
    misses.push(`${c.name}: no test file ${rel}`);
    continue;
  }
  counts.components++;
  const text = readFileSync(file, 'utf8');
  const miss = (what) => misses.push(`${c.name}: ${what} not in ${rel}`);

  for (const { name } of c.args) {
    counts.args++;
    if (!has(text, `@${escape(name)}(?![\\w-])`)) miss(`arg @${name}`);
  }
  for (const { name } of c.callbacks) {
    counts.callbacks++;
    if (!has(text, `(?<![\\w-])@?${escape(name)}(?![\\w-])`)) miss(`callback @${name}`);
  }
  for (const { name } of c.blocks) {
    counts.blocks++;
    const pattern = name === 'default' ? `</${escape(c.name)}\\s*>` : `<:${escape(name)}(?![\\w-])`;
    if (!has(text, pattern)) miss(name === 'default' ? 'default block (block form)' : `block <:${name}>`);
  }
}

if (misses.length) {
  for (const m of misses) console.error(m);
  console.error(`\n${misses.length} misses across ${components.length} components.`);
  process.exit(1);
}
console.log(`Contract coverage: ${counts.components} components, ${counts.args} args, ${counts.callbacks} callbacks, ${counts.blocks} blocks.`);
