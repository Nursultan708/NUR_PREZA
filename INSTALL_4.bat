@echo off
setlocal
cd /d "%~dp0"
set "ROOT=D:\NUR_PREZA\NUR_PREZA_2"
if exist "%~dp0mobile\package.json" set "ROOT=%~dp0"
if not exist "%ROOT%\mobile\package.json" (echo Existing Expo project not found: %ROOT% & pause & exit /b 1)
if not exist "%ROOT%\backup_before_4" mkdir "%ROOT%\backup_before_4"
for %%F in (App.js studio.html prepare.cjs) do (
 if exist "%ROOT%\mobile\%%F" if not exist "%ROOT%\backup_before_4\%%F" copy /Y "%ROOT%\mobile\%%F" "%ROOT%\backup_before_4\%%F" >nul
 copy /Y "%~dp0%%F" "%ROOT%\mobile\%%F" >nul || goto fail
)
cd /d "%ROOT%\mobile"
call npx.cmd expo install expo-image-picker react-native-webview expo-file-system expo-sharing expo-print
if errorlevel 1 goto fail
node prepare.cjs || goto fail
echo NUR PREZA 4.0 Blue Studio. Scan NEW QR code.
call npx.cmd expo start --clear --lan
pause
exit /b
:fail
echo Update failed. Send screenshot.
pause
exit /b 1
