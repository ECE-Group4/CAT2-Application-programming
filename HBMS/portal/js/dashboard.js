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
