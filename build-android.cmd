@echo off
setlocal
cd /d "%~dp0frontend" || exit /b 1
call flutter pub get || goto fail
call flutter build apk --debug || goto fail
copy /Y "build\app\outputs\flutter-apk\app-debug.apk" "..\CleanFoodAI-demo.apk" || goto fail
echo APK ready: %~dp0CleanFoodAI-demo.apk
pause
exit /b 0
:fail
echo Build failed. See the first error above.
pause
exit /b 1
