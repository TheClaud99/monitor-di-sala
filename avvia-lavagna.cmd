@echo off
rem Apre la lavagna a schermo intero con Microsoft Edge.
rem Usa un profilo tutto suo: i testi scritti restano salvati li dentro.
setlocal
set "PAGINA=%~dp0lavagna.html"
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" goto :manca
start "" "%EDGE%" --app="file:///%PAGINA:\=/%" --start-fullscreen --no-first-run --user-data-dir="%LOCALAPPDATA%\Lavagna"
exit /b 0
:manca
echo Microsoft Edge non trovato.
echo Apri lavagna.html con un altro browser e premi F11.
pause
exit /b 1
