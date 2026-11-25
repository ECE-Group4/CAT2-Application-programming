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
