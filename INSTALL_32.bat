@echo off
setlocal
cd /d "%~dp0"
set "SRC=%~dp0studio.html"
set "ROOT=D:\NUR_PREZA\NUR_PREZA_2"
if exist "%~dp0mobile\package.json" set "ROOT=%~dp0"
if not exist "%ROOT%\mobile\package.json" (echo Existing mobile project not found: %ROOT% & pause & exit /b 1)
if not exist "%SRC%" (echo studio.html missing & pause & exit /b 1)
if /I not "%SRC%"=="%ROOT%\studio.html" (copy /Y "%SRC%" "%ROOT%\studio.html" >nul || goto fail)
copy /Y "%SRC%" "%ROOT%\mobile\studio.html" >nul || goto fail
cd /d "%ROOT%\mobile"
node prepare.cjs || goto fail
echo NUR PREZA 3.2 Mobile installed. Scan NEW QR code.
call npx.cmd expo start --clear --lan
pause
exit /b
:fail
echo Update failed.
pause
exit /b 1
