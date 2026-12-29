@echo off
rem Apre la schermata a tutto schermo sul secondo monitor. Il lavoro lo fa avvia-monitor.ps1.
rem Su un PC con un monitor solo, per provare: avvia-monitor.cmd -Prova
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0avvia-monitor.ps1" %*
