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
