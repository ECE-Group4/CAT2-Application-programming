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
