@echo off
setlocal
cd /d "%~dp0frontend"
if exist "..\.tooling\flutter\bin\flutter.bat" set "PATH=%CD%\..\.tooling\flutter\bin;%PATH%"
if not exist ".env" (
  echo Missing frontend\.env. See SETUP.md for Firebase or use flutter run -d chrome for Guest.
  exit /b 1
)
call flutter run -d web-server --web-hostname=localhost --web-port=8712 --dart-define-from-file=.env
