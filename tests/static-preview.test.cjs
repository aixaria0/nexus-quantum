'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const html = fs.readFileSync(path.join(__dirname, '..', 'index.html'), 'utf8');
assert.match(html, /client-side interface preview/);
assert.match(html, /not live prover, simulator, hardware, or experimental output/);
assert.match(html, /MODE: STATIC PREVIEW/);
assert.match(html, /NOT EXECUTED/);
assert.match(html, /NO PROOF RUN IN THIS BROWSER/);
assert.equal((html.match(/Not measured/g) || []).length, 2);
assert.doesNotMatch(html, /Math\.random|LOCKED: TRUE|EXECUTION GATE: OPEN|= PASS\.|SYSTEM: ONLINE/);

const inline = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
assert.equal(inline.length, 1);
const intervals = [];
const log = { children: [], prepend(item) { this.children.unshift(item); item.remove = () => this.children.splice(this.children.indexOf(item), 1); }, get lastElementChild() { return this.children.at(-1); } };
let chart;
const document = {
  getElementById(id) { return id === 'agent-log' ? log : { getContext() { return {}; } }; },
  createElement() { return {}; }
};
class Chart {
  constructor(_ctx, config) { this.data = config.data; this.updates = 0; chart = this; }
  update() { this.updates++; }
}
vm.runInNewContext(inline[0], { document, Chart, setInterval(fn, ms) { assert.equal(ms, 2000); intervals.push(fn); } });
assert.equal(intervals.length, 2);
for (let i = 0; i < 100; i++) intervals.forEach(fn => fn());
assert.equal(log.children.length, 30);
assert(log.children.every(item => /SCRIPTED.*EXAMPLE:/.test(item.innerText)));
assert(log.children.every(item => !/PASS|EXECUTED:|VERIFIED/.test(item.innerText)));
assert.equal(chart.data.labels.length, 25);
assert.equal(chart.data.datasets[0].data.length, 25);
assert.match(chart.data.datasets[0].label, /Synthetic example score \(not measured\)/);
assert.equal(chart.updates, 100);
assert(chart.data.datasets[0].data.every(n => Number.isFinite(n) && n >= 0));
console.log('PASS: offline preview labels, scripted events, bounded trace and no false proof/hardware status');
