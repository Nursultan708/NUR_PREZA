@echo off
setlocal
cd /d "%~dp0mobile"
if not exist package.json (echo Missing mobile project & pause & exit /b 1)
call npx.cmd expo install react-native-webview expo-file-system expo-sharing expo-print
if errorlevel 1 goto fail
node prepare.cjs || goto fail
echo NUR PREZA 5.0 BETA - scan the NEW QR code.
call npx.cmd expo start --clear --lan --port 8096
pause
exit /b
:fail
echo Startup failed. Send screenshot.
pause
exit /b 1
