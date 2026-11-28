@echo off
cd /d "%~dp0"
if not exist "mobile\package.json" (echo Copy UPDATE.bat and studio.html into your existing NUR_PREZA_2 folder. & pause & exit /b 1)
copy /Y studio.html mobile\studio.html >nul
if errorlevel 1 goto fail
cd mobile
node prepare.cjs
if errorlevel 1 goto fail
call npx.cmd expo start --clear --lan
pause
exit /b
:fail
echo Update failed.
pause
