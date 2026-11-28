@echo off
setlocal
cd /d "%~dp0"
set "SRC=%~dp0"
set "ROOT=D:\NUR_PREZA\NUR_PREZA_2"
if not exist "%ROOT%\mobile\package.json" (echo Expo project not found: %ROOT% & pause & exit /b 1)
if not exist "%ROOT%\backup_before_41" mkdir "%ROOT%\backup_before_41"
for %%F in (App.js studio.html prepare.cjs START.bat) do if exist "%ROOT%\%%F" if not exist "%ROOT%\backup_before_41\%%F" copy /Y "%ROOT%\%%F" "%ROOT%\backup_before_41\%%F" >nul
for %%F in (App.js studio.html prepare.cjs) do (
 copy /Y "%SRC%%%F" "%ROOT%\%%F" >nul || goto fail
 copy /Y "%SRC%%%F" "%ROOT%\mobile\%%F" >nul || goto fail
)
copy /Y "%SRC%START.bat" "%ROOT%\START.bat" >nul || goto fail
cd /d "%ROOT%"
call START.bat
exit /b %errorlevel%
:fail
echo Update failed. Send screenshot.
pause
exit /b 1
