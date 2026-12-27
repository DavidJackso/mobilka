@echo off
cd /d "%~dp0"
if not exist "build\web\index.html" goto missing
where node >nul 2>&1 || goto missing
start "" "http://127.0.0.1:8755/"
node demo.cjs
exit /b
:missing
echo This demo needs Node.js and the build/web folder.
pause
