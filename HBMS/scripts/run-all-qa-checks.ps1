# ==============================================================================
# HBMS UNIFIED CROSS-PLATFORM QA & VERIFICATION TEST SUITE (Windows PowerShell)
# Kirinyaga University | ECE 2423: Advanced Programming - Group 4
# Case Study: County Referral Hospital Biomedical Equipment Maintenance & SLA
# ==============================================================================
$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$HbmsRoot = Split-Path -Parent $ScriptDir
$RepoRoot = Split-Path -Parent $HbmsRoot

function Resolve-PythonExe {
    $candidates = @()
    $localPy = Get-ChildItem "$env:LOCALAPPDATA\Python\pythoncore-*\python.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($localPy) { $candidates += $localPy.FullName }
    foreach ($cmdName in @('py', 'python', 'python3')) {
        $cmd = Get-Command $cmdName -ErrorAction SilentlyContinue
