#!/usr/bin/env node
// Render an HTML/SVG design to PNG (and optionally PDF) with exact, crisp text.
//
// Usage:
//   node render.mjs <input.html|input.svg> <out-prefix> [--size 1080x1080,1080x1920] [--scale 2] [--pdf]
//
// - Each --size renders one PNG: <out-prefix>-<W>x<H>.png. The page reads its
//   canvas size from CSS vars --w / --h, so one responsive design can be
//   exported to several formats (post, story, banner) in one run.
// - Waits for web fonts (document.fonts.ready) so Arabic/Latin text never
//   falls back to a default font.
// - Fails loudly if any text overflows its box (elements marked [data-fit])
//   or if the page logs errors, so a broken render is never shipped.
import path from 'node:path';
import fs from 'node:fs';
import { createRequire } from 'node:module';
// require() honours NODE_PATH / global installs, unlike a bare ESM import.
const require = createRequire(path.join(process.cwd(), 'noop.js'));
const { chromium } = require('playwright');

const args = process.argv.slice(2);
if (args.length < 2) {
  console.error('usage: node render.mjs <input.html|svg> <out-prefix> [--size WxH[,WxH...]] [--scale N] [--pdf]');
  process.exit(2);
}
const [input, outPrefix] = args;
const opt = (name, def) => {
  const i = args.indexOf(`--${name}`);
  return i === -1 ? def : args[i + 1];
};
const sizes = opt('size', '1080x1080').split(',').map(s => s.trim().split('x').map(Number));
const scale = Number(opt('scale', '2'));
const wantPdf = args.includes('--pdf');

const abs = path.resolve(input);
if (!fs.existsSync(abs)) { console.error(`not found: ${abs}`); process.exit(2); }
fs.mkdirSync(path.dirname(path.resolve(outPrefix)), { recursive: true });

const browser = await chromium.launch();
let failed = false;
try {
  for (const [w, h] of sizes) {
    const page = await browser.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: scale });
    const errors = [];
    page.on('pageerror', e => errors.push(String(e)));
    page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
    await page.goto('file://' + abs, { waitUntil: 'networkidle' });
    await page.evaluate(([w, h]) => {
      document.documentElement.style.setProperty('--w', w + 'px');
      document.documentElement.style.setProperty('--h', h + 'px');
    }, [w, h]);
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(150);

    // Quality gates
    const report = await page.evaluate(() => {
      const overflow = [...document.querySelectorAll('[data-fit]')]
        .filter(el => {
          // Tight display leading lets glyph ink (descenders, Arabic marks)
          // poke past the line box by design; only flag real overflow.
          const tol = parseFloat(getComputedStyle(el).fontSize) * 0.3;
          return el.scrollWidth > el.clientWidth + 2 || el.scrollHeight > el.clientHeight + tol;
        })
        .map(el => (el.id || el.className || el.tagName) + ': "' + el.textContent.trim().slice(0, 40) + '"');
      // Anything with text pushed off the canvas (layout overflowed the page).
      const W = innerWidth, H = innerHeight;
      [...document.body.querySelectorAll('*')].forEach(el => {
        if (!el.childNodes.length || ![...el.childNodes].some(n => n.nodeType === 3 && n.textContent.trim())) return;
        const r = el.getBoundingClientRect();
        if (r.width && (r.left < -1 || r.top < -1 || r.right > W + 1 || r.bottom > H + 1))
          overflow.push('off-canvas ' + el.tagName + ': "' + el.textContent.trim().slice(0, 40) + '"');
      });
      const fontsMissing = [...document.fonts].filter(f => f.status === 'error').map(f => f.family);
      return { overflow, fontsMissing };
    });
    const out = `${outPrefix}-${w}x${h}.png`;
    await page.screenshot({ path: out, clip: { x: 0, y: 0, width: w, height: h } });
    if (wantPdf) await page.pdf({ path: `${outPrefix}-${w}x${h}.pdf`, width: `${w}px`, height: `${h}px`, printBackground: true });

    const problems = [
      ...report.overflow.map(o => `text overflow → ${o}`),
      ...report.fontsMissing.map(f => `font failed to load → ${f}`),
      ...errors.map(e => `page error → ${e}`),
    ];
    console.log(`${problems.length ? 'WARN' : 'OK  '} ${out} (${w * scale}x${h * scale}px)`);
    problems.forEach(p => console.log('     ' + p));
    if (problems.length) failed = true;
    await page.close();
  }
} finally {
  await browser.close();
}
process.exit(failed ? 1 : 0);
