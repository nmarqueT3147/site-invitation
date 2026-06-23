@echo off
REM Double-click launches the PowerShell script with Bypass execution policy.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName System.Windows.Forms; & '%~dp0publish_oneclick.ps1'"
pause
