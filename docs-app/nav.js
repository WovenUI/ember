// Sidebar groups, shared by the shell and the overview page index.
export const NAV_SECTIONS = [
  {
    label: 'Getting started',
    items: [
      { route: 'woven.index', label: 'Overview', icon: '⌂' },
      { route: 'woven.internals', label: 'Hosts and services', icon: '⚙' },
      { route: 'woven.utilities', label: 'Utilities', icon: '⇥' },
    ],
  },
  {
    label: 'Actions',
    items: [{ route: 'woven.button', label: 'Button', icon: '▭' }],
  },
  {
    label: 'Data display',
    items: [
      { route: 'woven.avatar', label: 'Avatar', icon: '👤' },
      { route: 'woven.badge', label: 'Badge', icon: '◉' },
      { route: 'woven.list', label: 'List', icon: '☰' },
      { route: 'woven.tag', label: 'Tag', icon: '🏷' },
      { route: 'woven.timeline', label: 'Timeline', icon: '⋮' },
    ],
  },
  {
    label: 'Feedback and status',
    items: [
      { route: 'woven.alert', label: 'Alert', icon: '⚠' },
      { route: 'woven.indicators', label: 'Dot, Spinner, Skeleton', icon: '◌' },
      { route: 'woven.empty-state', label: 'Empty state', icon: '∅' },
      { route: 'woven.progress', label: 'Progress', icon: '▰' },
    ],
  },
  {
    label: 'Surfaces and text',
    items: [
      { route: 'woven.card', label: 'Card and Stat', icon: '▢' },
      { route: 'woven.code', label: 'Code', icon: '‹›' },
      { route: 'woven.divider', label: 'Divider', icon: '―' },
      { route: 'woven.panel', label: 'Panel and Toolbar', icon: '▦' },
      { route: 'woven.typography', label: 'Typography', icon: 'A' },
    ],
  },
  {
    label: 'Navigation and layout',
    items: [
      { route: 'woven.breadcrumb', label: 'Breadcrumb', icon: '›' },
      { route: 'woven.page-header', label: 'Page header', icon: '⌂' },
      { route: 'woven.pagination', label: 'Pagination', icon: '⋯' },
      { route: 'woven.shell', label: 'Shell', icon: '▣' },
    ],
  },
  {
    label: 'Forms',
    items: [
      { route: 'woven.checkbox', label: 'Checkbox, Radio, Toggle', icon: '☑' },
      { route: 'woven.field', label: 'Field and layout', icon: '▣' },
      { route: 'woven.form', label: 'Form', icon: '▤' },
      { route: 'woven.input', label: 'Input, Textarea, Select', icon: '▤' },
      { route: 'woven.segmented', label: 'Segmented', icon: '⇄' },
    ],
  },
  {
    label: 'Overlays and disclosure',
    items: [
      { route: 'woven.accordion', label: 'Accordion', icon: '▤' },
      { route: 'woven.confirm', label: 'Confirm dialog', icon: '◫' },
      { route: 'woven.drawer', label: 'Drawer', icon: '▥' },
      { route: 'woven.dropdown', label: 'Dropdown', icon: '▾' },
      { route: 'woven.modal', label: 'Modal', icon: '▢' },
      { route: 'woven.popover', label: 'Popover', icon: '◈' },
      { route: 'woven.tooltip', label: 'Tooltip', icon: '◭' },
    ],
  },
  {
    label: 'Interactive components',
    items: [
      { route: 'woven.table', label: 'Table', icon: '▦' },
      { route: 'woven.tabs', label: 'Tabs', icon: '▤' },
    ],
  },
  {
    label: 'Patterns',
    items: [{ route: 'woven.recipes', label: 'Page recipes', icon: '▤' }],
  },
];
