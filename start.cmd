@echo off
cd /d "%~dp0"
set "py=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if not exist "%py%" set "py=python"
"%py%" run.py && "%py%" demo.py
pause
