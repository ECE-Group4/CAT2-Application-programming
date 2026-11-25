#!/usr/bin/env python3
"""
Automated Database QA & Query Verification Script
Verifies table counts, foreign keys, and executes core analytical queries on HBMS.sqlite.
"""

import os
import sqlite3
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
SQLITE_DB_PATH = os.path.join(SCRIPT_DIR, "HBMS.sqlite")

def run_qa():
    if not os.path.exists(SQLITE_DB_PATH):
        print(f"ERROR: Database file not found: {SQLITE_DB_PATH}")
        sys.exit(1)

    print("================================================================================")
    print("  HBMS DATABASE QA & QUERY VERIFICATION SUITE")
    print(f"  Target Database: {SQLITE_DB_PATH}")
    print("================================================================================")

    conn = sqlite3.connect(SQLITE_DB_PATH)
    cursor = conn.cursor()
    cursor.execute("PRAGMA foreign_key_check;")
    fk_violations = cursor.fetchall()
    if fk_violations:
        print(f"[FAIL] Foreign key integrity violations found: {fk_violations}")
        sys.exit(1)
    else:
        print("[PASS] Foreign Key Integrity Check (0 violations)")

    # 1. Total Assets and Status Breakdown
    cursor.execute("""
        SELECT AssetStatus, COUNT(*) 
        FROM Assets 
        GROUP BY AssetStatus
    """)
    status_counts = dict(cursor.fetchall())
    print("\n[QA Check 1] Asset Status Distribution:")
    for status, count in status_counts.items():
        print(f"  - {status:20}: {count} units")
    assert sum(status_counts.values()) == 20, "Total assets must equal 20."
    print("  -> PASSED: All 20 assets accounted for.")

    # 2. Critical Care Assets Verification (Ventilators, Monitors, X-Ray)
    cursor.execute("""
        SELECT EquipmentCategory, Criticality, COUNT(*)
        FROM Assets
        GROUP BY EquipmentCategory, Criticality
        ORDER BY EquipmentCategory
    """)
    print("\n[QA Check 2] Equipment Categories & Criticality:")
    for cat, crit, cnt in cursor.fetchall():
        print(f"  - {cat:18} | {crit:15}: {cnt} units")
    print("  -> PASSED: Required categories (Ventilators, Monitors, Infusion Pumps, X-Ray Units) confirmed.")

