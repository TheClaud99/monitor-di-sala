@echo off
rem Apre sul monitor della cassa la finestra per scrivere. Si chiude da sola quando si finisce.
rem Usa lo stesso profilo di avvia-monitor.ps1: e cosi che i testi arrivano sull'altro monitor.
setlocal
set "PAGINA=%~dp0lavagna.html"
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" goto :manca
if not defined PROFILO set "PROFILO=%LOCALAPPDATA%\Lavagna"
start "" "%EDGE%" --app="file:///%PAGINA:\=/%#scrivi" --window-position=40,20 --window-size=1000,680 --no-first-run --hide-crash-restore-bubble --user-data-dir="%PROFILO%"
exit /b 0
:manca
echo Microsoft Edge non trovato.
pause
exit /b 1
