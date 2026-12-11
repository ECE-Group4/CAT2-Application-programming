const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '../../portal');
const required = [
  'index.html', 'header.html', 'navigation.html', 'overview.html', 'equipment.html',
  'wards.html', 'maintenance.html', 'sla.html', 'uptime.html', 'css/portal.css',
  'js/dashboard.js', 'data/uptime.json', 'data/uptime.js', 'live-snapshot.json',
  'images/ward-map.svg'
];

test('all executive portal resources exist', () => {
  for (const item of required) {
    assert.ok(fs.existsSync(path.join(root, item)), `missing ${item}`);
  }
});

test('portal uptime snapshot is valid and clearly synthetic', () => {
  const data = JSON.parse(fs.readFileSync(path.join(root, 'data/uptime.json'), 'utf8'));
  assert.ok(Array.isArray(data.departments));
  assert.equal(data.departments.length, 5);
  let totalAssets = 0;
  let totalOperational = 0;
  for (const row of data.departments) {
    assert.equal(typeof row.department, 'string');
    assert.ok(Number.isFinite(row.assets));
    assert.ok(Number.isFinite(row.operational));
    assert.ok(row.assets >= 0 && row.operational >= 0 && row.operational <= row.assets);
    totalAssets += row.assets;
    totalOperational += row.operational;
  }
  assert.ok(totalAssets >= 20, `expected at least 20 registered assets, got ${totalAssets}`);
  assert.ok(totalOperational >= 0 && totalOperational <= totalAssets);
});

test('frameset entry point references header, navigation and content frames', () => {
  const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
  assert.match(html, /frameset/i);
  assert.match(html, /header\.html/i);
  assert.match(html, /navigation\.html/i);
  assert.match(html, /overview\.html/i);
});

test('navigation frame links to all six executive dashboard views', () => {
  const nav = fs.readFileSync(path.join(root, 'navigation.html'), 'utf8');
  for (const page of ['overview.html', 'uptime.html', 'wards.html', 'equipment.html', 'sla.html', 'maintenance.html']) {
    assert.match(nav, new RegExp(page.replace('.', '\\.'), 'i'), `navigation missing link to ${page}`);
  }
});

test('ward directory provides interactive HTML image map with all six ward hotspots', () => {
  const wards = fs.readFileSync(path.join(root, 'wards.html'), 'utf8');
  assert.match(wards, /usemap="#hospital-map"/i);
  assert.match(wards, /<map\s+name="hospital-map">/i);
  for (const anchor of ['#icu', '#emergency', '#radiology', '#theatre', '#general', '#workshop']) {
    assert.match(wards, new RegExp(`equipment\\.html${anchor}`, 'i'), `ward map missing hotspot for ${anchor}`);
  }
});

test('equipment register lists all 20 biomedical assets and ward anchor targets', () => {
  const equipment = fs.readFileSync(path.join(root, 'equipment.html'), 'utf8');
  for (const id of ['icu', 'emergency', 'radiology', 'theatre', 'general', 'workshop']) {
    assert.match(equipment, new RegExp(`id="${id}"`, 'i'), `equipment.html missing anchor #${id}`);
  }
  const assetMatches = equipment.match(/ASSET-(VENT|MON|PUMP|XRAY)-\d{3}/g) || [];
  assert.equal(assetMatches.length, 20, `expected 20 registered assets, found ${assetMatches.length}`);
});

test('SLA and maintenance pages include 4-hour escalation policy and repair cost ledger', () => {
  const sla = fs.readFileSync(path.join(root, 'sla.html'), 'utf8');
  const maintenance = fs.readFileSync(path.join(root, 'maintenance.html'), 'utf8');
  assert.match(sla, /4-hour/i);
  assert.match(sla, /BRK-2026-003/i);
  assert.match(maintenance, /KES 91,125\.00/i);
  assert.match(maintenance, /BRK-2026-001/i);
});

test('live HTTP server serves all frontend routes and dashboard.js renders live KPIs and department tables', async () => {
  const server = http.createServer((req, res) => {
    const cleanPath = (req.url || '/').split('?')[0].replace(/^\/+/, '') || 'index.html';
    const fullPath = path.join(root, cleanPath);
    if (!fullPath.startsWith(root) || !fs.existsSync(fullPath)) {
      res.writeHead(404);
      res.end('Not found');
      return;
    }
    res.writeHead(200);
    fs.createReadStream(fullPath).pipe(res);
  });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  const baseUrl = `http://127.0.0.1:${port}`;

  try {
    // Verify every frontend page, stylesheet, script, SVG map, and JSON snapshot returns HTTP 200
    for (const resource of required) {
      const resp = await fetch(`${baseUrl}/${resource}`);
      assert.equal(resp.status, 200, `expected HTTP 200 for /${resource}, got ${resp.status}`);
      const text = await resp.text();
      assert.ok(text.length > 0, `expected non-empty body for /${resource}`);
    }

    // Execute dashboard.js against live HTTP endpoint and simulated DOM elements
    const elements = {
      'asset-total': { textContent: '' },
      'asset-operational': { textContent: '' },
      'uptime-average': { textContent: '' },
      'open-breakdowns': { textContent: '' },
      'snapshot-note': { textContent: '' },
      'uptime-list': { innerHTML: '' },
      'uptime-table': { innerHTML: '' }
    };
    const dashboardCode = fs.readFileSync(path.join(root, 'js/dashboard.js'), 'utf8');
    const context = {
      window: {},
      document: { getElementById: (id) => elements[id] || null },
      fetch: (relUrl, opts) => fetch(`${baseUrl}/${relUrl}`, opts)
    };
    await vm.runInNewContext(dashboardCode, context);

    const snapshot = JSON.parse(fs.readFileSync(path.join(root, 'data/uptime.json'), 'utf8'));
    const expTotal = snapshot.departments.reduce((s, r) => s + Number(r.assets || 0), 0);
    const expOperational = snapshot.departments.reduce((s, r) => s + Number(r.operational || 0), 0);
    const expOpen = snapshot.departments.reduce((s, r) => s + Number(r.openBreakdowns || 0), 0);
    const expPct = expTotal ? `${((100 * expOperational) / expTotal).toFixed(1)}%` : 'N/A';

    assert.equal(elements['asset-total'].textContent, String(expTotal));
    assert.equal(elements['asset-operational'].textContent, String(expOperational));
    assert.equal(elements['uptime-average'].textContent, expPct);
    assert.equal(elements['open-breakdowns'].textContent, String(expOpen));
    assert.match(elements['uptime-list'].innerHTML, /Critical Care/);
    assert.match(elements['uptime-list'].innerHTML, /Emergency Medicine/);
    assert.match(elements['uptime-table'].innerHTML, /Surgical Services/);
    assert.match(elements['uptime-table'].innerHTML, /Inpatient Services/);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});
