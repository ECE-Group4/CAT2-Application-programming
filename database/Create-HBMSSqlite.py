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
