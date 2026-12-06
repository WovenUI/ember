// Prerender of the docs app (pnpm docs:build, after vite build): loads every route of dist-docs in headless Chrome
// and writes dist-docs/<route>/index.html with the rendered markup, title, description, canonical URL and share meta,
// the share images in dist-docs/og/<slug>.png, 404.html and sitemap.xml. Usage: node scripts/prerender.mjs
// Chrome: CHROME=<path> or the default macOS install.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, normalize } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ogImage, ogImageSize } from './og.mjs';

const root = join(import.meta.dirname, '..');
const OUT = join(root, 'dist-docs');
const SITE = new URL(JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).homepage);
const BASE = SITE.pathname;
const CHROME = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const PROFILE = join(root, 'node_modules/.cache/prerender-chrome');
const NOT_FOUND = { title: 'Page not found | WovenUI', description: 'This page does not exist in the WovenUI Ember docs.' };

// Routes: the landing page, then every docs page of the sidebar. The router must not hold a page the sidebar lacks.
const { NAV_SECTIONS } = await import(pathToFileURL(join(root, 'docs-app/nav.js')).href);
const pages = NAV_SECTIONS.flatMap((section) => section.items.map((item) => item.route.replace(/^woven\./, '')));
const routerPages = [...readFileSync(join(root, 'docs-app/router.js'), 'utf8').matchAll(/this\.route\('([a-z-]+)'/g)]
  .map((match) => match[1])
  .filter((name) => !['woven', 'record', 'legacy'].includes(name));
const missing = routerPages.filter((name) => !pages.includes(name));
if (missing.length) throw new Error(`prerender: routes not in docs-app/nav.js: ${missing.join(', ')}`);
const routes = [
  { path: '/', slug: 'home' },
  ...pages.map((page) => (page === 'index' ? { path: '/docs/', slug: 'docs' } : { path: `/docs/${page}/`, slug: page })),
];

const template = readFileSync(join(OUT, 'index.html'), 'utf8');
if (template.includes('id="prerender"')) throw new Error('prerender: dist-docs/index.html is already prerendered; run vite build first');
const escape = (text) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

function replaceOnce(html, pattern, value) {
  if (!pattern.test(html)) throw new Error(`prerender: ${pattern} not found in dist-docs/index.html`);
  return html.replace(pattern, () => value);
}

// Ember renders into #app without clearing it, so the static copy sits beside it and goes when the app renders.
const SWAP = `<script>
      (() => {
        const app = document.getElementById('app');
        new MutationObserver((records, observer) => {
          if (!app.firstChild) return;
          document.getElementById('prerender')?.remove();
          observer.disconnect();
        }).observe(app, { childList: true });
      })();
    </script>`;

function page(markup, head) {
  let html = replaceOnce(template, /<title>[^<]*<\/title>/, `<title>${escape(head.title)}</title>`);
  html = replaceOnce(html, /<meta name="description" content="[^"]*"\s*\/?>/, `<meta name="description" content="${escape(head.description)}">\n    ${head.meta.join('\n    ')}`);
  return replaceOnce(html, /<div id="app"><\/div>/, `<div id="prerender">${markup}</div>\n    <div id="app"></div>\n    ${SWAP}`);
}

function shareMeta({ title, description, heading }, url, image, type) {
  const alt = `${heading}, WovenUI Ember`;
  return [
    `<link rel="canonical" href="${escape(url)}">`,
    `<meta property="og:title" content="${escape(title)}">`,
    `<meta property="og:type" content="${type}">`,
    `<meta property="og:url" content="${escape(url)}">`,
    '<meta property="og:locale" content="en">',
    `<meta property="og:description" content="${escape(description)}">`,
    '<meta property="og:site_name" content="WovenUI">',
    `<meta property="og:image" content="${escape(image)}">`,
    `<meta property="og:image:width" content="${ogImageSize.width}">`,
    `<meta property="og:image:height" content="${ogImageSize.height}">`,
    `<meta property="og:image:alt" content="${escape(alt)}">`,
    '<meta name="twitter:card" content="summary_large_image">',
    `<meta name="twitter:title" content="${escape(title)}">`,
    `<meta name="twitter:image" content="${escape(image)}">`,
    `<meta name="twitter:image:alt" content="${escape(alt)}">`,
  ];
}

const write = (file, content) => {
  mkdirSync(join(file, '..'), { recursive: true });
  writeFileSync(file, content);
};

// Static server for dist-docs: files as they are, the unrendered shell for every other path.
const TYPES = { '.js': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf', '.txt': 'text/plain', '.json': 'application/json' };
const server = createServer((request, response) => {
  const path = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
  const file = path.startsWith(BASE) && join(OUT, normalize(path.slice(BASE.length)));
  if (file && file.startsWith(OUT) && existsSync(file) && statSync(file).isFile() && extname(file) !== '.html') {
    response.writeHead(200, { 'content-type': TYPES[extname(file)] ?? 'application/octet-stream' });
    response.end(readFileSync(file));
  } else {
    response.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
    response.end(template);
  }
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const origin = `http://127.0.0.1:${server.address().port}`;

// Headless Chrome over the DevTools protocol.
if (!existsSync(CHROME)) throw new Error(`prerender: Chrome not found at ${CHROME}; set CHROME`);
mkdirSync(PROFILE, { recursive: true });
const portFile = join(PROFILE, 'DevToolsActivePort');
if (existsSync(portFile)) writeFileSync(portFile, '');
const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${PROFILE}`, '--no-first-run', '--no-default-browser-check', '--window-size=1280,900', 'about:blank'], { stdio: 'ignore' });

let socket;
const pending = new Map();
const listeners = new Set();
let nextId = 0;
const send = (method, params = {}, sessionId) =>
  new Promise((resolve, reject) => {
    const id = ++nextId;
    pending.set(id, { resolve, reject, method });
    socket.send(JSON.stringify({ id, method, params, sessionId }));
  });

const SETTLE = `new Promise((resolve) => {
  const start = Date.now();
  let quietSince = Date.now();
  new MutationObserver(() => (quietSince = Date.now())).observe(document, { subtree: true, childList: true, attributes: true, characterData: true });
  const check = () => {
    const ready = document.querySelector('#app h1') && Date.now() - quietSince > 500;
    if (ready || Date.now() - start > 20000) resolve();
    else setTimeout(check, 100);
  };
  check();
})`;

const EXTRACT = `(() => {
  const app = document.getElementById('app');
  const text = (element) => element?.textContent.replace(/\\s+/g, ' ').trim() ?? '';
  return JSON.stringify({
    html: app.innerHTML,
    path: location.pathname,
    title: document.title,
    headings: app.querySelectorAll('h1').length,
    heading: text(app.querySelector('h1')),
    description: text(app.querySelector('.woven-doc__header .wu-page-header-text, .kit-hero__sub')),
    header: (app.querySelector('.lp-skip')?.outerHTML ?? '') + (app.querySelector('header.site-header')?.outerHTML ?? ''),
  });
})()`;

async function render(path) {
  const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
  const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
  const errors = [];
  const listener = (message) => {
    if (message.sessionId === sessionId && message.method === 'Runtime.exceptionThrown') {
      const { exceptionDetails } = message.params;
      errors.push(exceptionDetails.exception?.description ?? exceptionDetails.text);
    }
  };
  listeners.add(listener);
  try {
    await send('Runtime.enable', {}, sessionId);
    await send('Page.enable', {}, sessionId);
    const loaded = new Promise((resolve) => {
      const onLoad = (message) => message.sessionId === sessionId && message.method === 'Page.loadEventFired' && (listeners.delete(onLoad), resolve());
      listeners.add(onLoad);
    });
    await send('Page.navigate', { url: `${origin}${BASE.slice(0, -1)}${path}` }, sessionId);
    await loaded;
    await send('Runtime.evaluate', { expression: SETTLE, awaitPromise: true }, sessionId);
    const { result } = await send('Runtime.evaluate', { expression: EXTRACT, returnByValue: true }, sessionId);
    const data = JSON.parse(result.value);
    const where = `${BASE.slice(0, -1)}${path}`;
    if (errors.length) throw new Error(`prerender: ${where} threw: ${errors.join('\n')}`);
    if (data.path !== where) throw new Error(`prerender: ${where} ended at ${data.path}`);
    if (!data.headings) throw new Error(`prerender: ${where} rendered no <h1>`);
    if (!data.description) throw new Error(`prerender: ${where} rendered no description (page header subtitle)`);
    return data;
  } finally {
    listeners.delete(listener);
    await send('Target.closeTarget', { targetId });
  }
}

try {
  let port;
  for (let tries = 0; !port && tries < 100; tries++) {
    await new Promise((resolve) => setTimeout(resolve, 100));
    port = existsSync(portFile) && readFileSync(portFile, 'utf8').split('\n');
    if (port && !port[1]) port = undefined;
  }
  if (!port) throw new Error('prerender: Chrome did not start');
  socket = new WebSocket(`ws://127.0.0.1:${port[0]}${port[1]}`);
  await new Promise((resolve, reject) => {
    socket.onopen = resolve;
    socket.onerror = reject;
  });
  socket.onmessage = ({ data }) => {
    const message = JSON.parse(data);
    if (message.id) {
      const { resolve, reject, method } = pending.get(message.id);
      pending.delete(message.id);
      if (message.error) reject(new Error(`prerender: ${method}: ${message.error.message}`));
      else resolve(message.result);
    } else for (const listener of [...listeners]) listener(message);
  };

  // Four pages at a time; the results keep the route order.
  const rendered = new Array(routes.length);
  let next = 0;
  await Promise.all(
    Array.from({ length: 4 }, async () => {
      while (next < routes.length) {
        const index = next++;
        rendered[index] = await render(routes[index].path);
      }
    }),
  );

  mkdirSync(join(OUT, 'og'), { recursive: true });
  const host = `${SITE.host}${BASE.replace(/\/$/, '')}`;
  for (const [index, { path, slug }] of routes.entries()) {
    const { html, title, heading, description } = rendered[index];
    const url = new URL(path.slice(1), SITE).href;
    const image = new URL(`og/${slug}.png`, SITE).href;
    const meta = shareMeta({ title, description, heading }, url, image, path === '/' ? 'website' : 'article');
    write(join(OUT, path, 'index.html'), page(html, { title, description, meta }));
    writeFileSync(join(OUT, 'og', `${slug}.png`), await ogImage({ title: heading, description }, host));
  }

  // The 404 page: served at any depth, so it holds absolute URLs only; never indexed. The app boots and renders the URL.
  const docsIndex = rendered[routes.findIndex(({ path }) => path === '/docs/')];
  const notFound = `${docsIndex.header}<main id="main" class="site-container"><h1>Page not found</h1><p>This page does not exist. <a href="${BASE}docs/">Browse the Ember docs</a>.</p></main>`;
  write(join(OUT, '404.html'), page(notFound, { ...NOT_FOUND, meta: ['<meta name="robots" content="noindex">'] }));

  // The sitemap lists every prerendered page at its absolute URL; robots.txt on the main site points at it.
  const urls = routes.map(({ path }) => `  <url><loc>${escape(new URL(path.slice(1), SITE).href)}</loc></url>`);
  write(join(OUT, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls.join('\n')}\n</urlset>\n`);

  console.log(`prerender: ${routes.length} pages, ${routes.length} share images, 404.html and sitemap.xml in dist-docs`);
} finally {
  if (socket?.readyState === WebSocket.OPEN) await send('Browser.close').catch(() => {});
  socket?.close();
  chrome.kill();
  server.close();
}
