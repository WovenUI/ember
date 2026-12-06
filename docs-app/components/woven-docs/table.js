import Component from '@glimmer/component';
import { service } from '@ember/service';

// Column presets keyed by @kind; cells flagged `code` render in a wu-code span.
const KINDS = {
  args: [
    { key: 'name', label: 'Name', code: true },
    { key: 'type', label: 'Type' },
    { key: 'default', label: 'Default', code: true },
    { key: 'description', label: 'Description' },
  ],
  callbacks: [
    { key: 'name', label: 'Callback', code: true },
    { key: 'signature', label: 'Arguments', code: true },
    { key: 'description', label: 'Description' },
  ],
  blocks: [
    { key: 'name', label: 'Block', code: true },
    { key: 'description', label: 'Description' },
  ],
  classes: [
    { key: 'name', label: 'Class', code: true },
    { key: 'description', label: 'Description' },
  ],
  attributes: [
    { key: 'name', label: 'Attribute', code: true },
    { key: 'type', label: 'Values' },
    { key: 'default', label: 'Default', code: true },
    { key: 'description', label: 'Description' },
  ],
  states: [
    { key: 'name', label: 'State', code: true },
    { key: 'description', label: 'Description' },
  ],
  api: [
    { key: 'name', label: 'Member', code: true },
    { key: 'signature', label: 'Signature', code: true },
    { key: 'description', label: 'Description' },
  ],
};
KINDS.methods = KINDS.api;

// Generated entries name args and callbacks without the @ the invocation uses; modifier arguments take none.
const AT = ['args', 'callbacks'];

// Backticked spans in generated descriptions render as code.
const parts = (value) =>
  String(value ?? '')
    .split('`')
    .map((text, index) => ({ text, code: index % 2 === 1 }))
    .filter((part) => part.text);

// Reference table for arguments, callbacks, blocks, classes and service APIs.
export default class WovenDocsTableComponent extends Component {
  @service docs;

  get columns() {
    return KINDS[this.args.kind] ?? KINDS.args;
  }

  get rows() {
    return this.source.map((row) => ({
      cells: this.columns.map((column) => ({
        key: column.key,
        code: Boolean(column.code),
        value: row[column.key],
        parts: parts(row[column.key]),
      })),
    }));
  }

  // @component reads the generated doc block; @rows stays for tables that describe no component.
  get source() {
    const { component, kind, rows } = this.args;
    if (!component) return rows ?? [];
    const doc = this.docs.component(component);
    const entries = doc?.[kind] ?? [];
    return AT.includes(kind) && doc?.kind !== 'modifier'
      ? entries.map((entry) => ({ ...entry, name: `@${entry.name}` }))
      : entries;
  }
}
