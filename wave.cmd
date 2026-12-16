@echo off
cd /d "%~dp0"
"C:\iverilog\gtkwave\bin\gtkwave.exe" trace.vcd view.gtkw
