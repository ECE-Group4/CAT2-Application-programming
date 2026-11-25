#!/usr/bin/env python3
"""
Cross-Platform Database Generator for HBMS
Converts MS Access schema and synthetic dataset into an SQLite3 database (HBMS.sqlite).
Enables seamless database operations, tests, and queries on Linux, macOS, and Windows.
"""

import os
import re
import sqlite3
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
SCHEMA_PATH = os.path.join(SCRIPT_DIR, "schema.sql")
DATASET_PATH = os.path.join(SCRIPT_DIR, "synthetic_dataset.sql")
SQLITE_DB_PATH = os.path.join(SCRIPT_DIR, "HBMS.sqlite")

def transform_ddl(sql: str) -> str:
    # Strip full-line comments and inline comments
    text = re.sub(r'--[^\n]*', '', sql)
    # Transform types
    text = re.sub(r'\bAUTOINCREMENT\s+PRIMARY\s+KEY\b', 'INTEGER PRIMARY KEY AUTOINCREMENT', text, flags=re.IGNORECASE)
    text = re.sub(r'\bYESNO\b', 'INTEGER', text, flags=re.IGNORECASE)
    text = re.sub(r'\bCURRENCY\b', 'DECIMAL(12,2)', text, flags=re.IGNORECASE)
    text = re.sub(r'\bLONGTEXT\b', 'TEXT', text, flags=re.IGNORECASE)
    text = re.sub(r'\bDATETIME\s+DEFAULT\s+NOW\(\)', 'DATETIME DEFAULT CURRENT_TIMESTAMP', text, flags=re.IGNORECASE)
    text = re.sub(r'\bDEFAULT\s+TRUE\b', 'DEFAULT 1', text, flags=re.IGNORECASE)
    text = re.sub(r'\bDEFAULT\s+FALSE\b', 'DEFAULT 0', text, flags=re.IGNORECASE)
    return text

