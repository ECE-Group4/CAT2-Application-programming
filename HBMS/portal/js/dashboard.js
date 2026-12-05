/* ============================================================================
 * HBMS Executive Portal Client Dashboard Script
 * Loads department availability snapshots from data/uptime.json (HTTP) with
 * automatic fallback to window.HBMS_UPTIME_DATA (data/uptime.js for file://).
 * ============================================================================ */

(async function renderExecutiveDashboard() {
  const fallbackData = {
    generatedAt: 'Synthetic demonstration snapshot',
    departments: [
      { department: 'Critical Care', assets: 2, operational: 2, openBreakdowns: 0 },
      { department: 'Emergency Medicine', assets: 4, operational: 3, openBreakdowns: 1 },
      { department: 'Imaging', assets: 3, operational: 3, openBreakdowns: 0 },
      { department: 'Surgical Services', assets: 5, operational: 4, openBreakdowns: 1 },
      { department: 'Inpatient Services', assets: 6, operational: 5, openBreakdowns: 1 }
    ]
  };

  let data =
    typeof window !== 'undefined' && window.HBMS_UPTIME_DATA
      ? window.HBMS_UPTIME_DATA
      : fallbackData;

  try {
    const response = await fetch('data/uptime.json', { cache: 'no-store' });
    if (response.ok) {
      data = await response.json();
    }
  } catch (_) {
    // file:// browsing uses window.HBMS_UPTIME_DATA from data/uptime.js
  }

  const rows = Array.isArray(data.departments) ? data.departments : [];
  const totalAssets = rows.reduce((sum, row) => sum + Number(row.assets || 0), 0);
  const operationalAssets = rows.reduce((sum, row) => sum + Number(row.operational || 0), 0);
  const openBreakdowns = rows.reduce((sum, row) => sum + Number(row.openBreakdowns || 0), 0);
  const averagePct = totalAssets ? (100 * operationalAssets) / totalAssets : 0;

  const setText = (id, value) => {
    const el = document.getElementById(id);
    if (el) el.textContent = value;
  };

  setText('asset-total', String(totalAssets));
  setText('asset-operational', String(operationalAssets));
  setText('uptime-average', totalAssets ? `${averagePct.toFixed(1)}%` : 'N/A');
  setText('open-breakdowns', String(openBreakdowns));
  setText(
    'snapshot-note',
    `Snapshot generated: ${data.generatedAt || 'not specified'}. Values are illustrative unless replaced by an authorised operational export.`
  );

  const listEl = document.getElementById('uptime-list');
  if (listEl) {
    listEl.innerHTML = rows
      .map((row) => {
        const pct = row.assets ? (100 * row.operational) / row.assets : 0;
        return (
          `<div class="bar-row">` +
          `<div class="bar-label"><span>${escapeHtml(row.department)}</span><b>${pct.toFixed(1)}%</b></div>` +
          `<div class="bar"><i style="width:${pct.toFixed(1)}%"></i></div>` +
          `</div>`
        );
      })
      .join('');
  }

  const tableEl = document.getElementById('uptime-table');
  if (tableEl) {
    tableEl.innerHTML = rows
      .map((row) => {
        const unavailable = Number(row.assets) - Number(row.operational);
        const pct = row.assets ? (100 * row.operational) / row.assets : 0;
        const badgeClass = pct >= 90 ? 'badge-ok' : 'badge-warn';
        return (
          `<tr>` +
          `<td>${escapeHtml(row.department)}</td>` +
          `<td>${row.assets}</td>` +
          `<td>${row.operational}</td>` +
          `<td>${unavailable}</td>` +
          `<td><span class="badge ${badgeClass}">${pct.toFixed(1)}%</span></td>` +
          `</tr>`
        );
      })
      .join('');
  }

  function escapeHtml(value) {
    return String(value).replace(/[&<>"']/g, (ch) => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;'
    }[ch]));
  }
})();
