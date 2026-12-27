@echo off
setlocal
cd /d "%~dp0"
if exist "%LOCALAPPDATA%\mobilka-tools\flutter\bin\flutter.bat" set "PATH=%LOCALAPPDATA%\mobilka-tools\flutter\bin;%PATH%"
call flutter pub get
if errorlevel 1 goto failed
call flutter run -d chrome --web-port=8756
if errorlevel 1 goto failed
exit /b
:failed
pause
