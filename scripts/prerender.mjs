#!/usr/bin/env node
// Writes prerendered static HTML into dist/: the home page gets the rendered
// navigation and hero, and /terminal gets its own title and description.
// Runs after the client build and the SSR build (see package.json "build").
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dist = path.join(root, 'dist');
const template = await readFile(path.join(dist, 'index.html'), 'utf8');
const { render } = await import(path.join(root, 'dist-ssr/entry-server.js'));

const writePage = async (file, html) => {
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file, html);
  console.log(`prerendered ${path.relative(root, file)}`);
};

// Home: inject the rendered app.
const home = template.replace('<div id="root"></div>', `<div id="root">${render('/')}</div>`);
await writePage(path.join(dist, 'index.html'), home);

// /terminal: static shell with route-specific meta; the client renders the app.
const terminalMeta = {
  '<title>Koji - Portfolio</title>': '<title>Portfolio Terminal - Koji</title>',
  '<meta name="description" content="Koji\'s Personal Portfolio - Developer & Creator" />':
    '<meta name="description" content="A command-driven second interface to Koji\'s portfolio." />',
  '<meta property="og:title" content="Koji - Portfolio" />':
    '<meta property="og:title" content="Portfolio Terminal - Koji" />',
  '<meta property="og:description" content="Developer & Creator Portfolio" />':
    '<meta property="og:description" content="A command-driven second interface to Koji\'s portfolio." />',
  '<meta property="og:url" content="https://koji.thedev.id/" />':
    '<meta property="og:url" content="https://koji.thedev.id/terminal" />',
};

let terminal = template;
for (const [from, to] of Object.entries(terminalMeta)) {
  if (!terminal.includes(from)) {
    throw new Error(`prerender: could not find ${from} in index.html`);
  }
  terminal = terminal.replace(from, to);
}
await writePage(path.join(dist, 'terminal.html'), terminal);
