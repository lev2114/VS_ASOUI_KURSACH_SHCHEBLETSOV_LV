@echo off
setlocal
set "py=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if not exist "%py%" set "py=python"
"%py%" "%~dp0custom.py" %*
pause
