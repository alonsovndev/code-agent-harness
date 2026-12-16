@rem Code Agent Harness native Windows CLI.
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cah.ps1" %*
exit /b %ERRORLEVEL%
