@echo off
setlocal
cd /d "%~dp0"
if exist ".tooling\flutter\bin\flutter.bat" set "PATH=%CD%\.tooling\flutter\bin;%PATH%"
if not exist backend\functions\node_modules\.bin\firebase.cmd (
  call npm.cmd ci --prefix backend/functions
  if errorlevel 1 exit /b 1
)
pushd frontend
call flutter pub get
if errorlevel 1 exit /b 1
rem FlutterFire restores the Auth Emulator connection on reload in debug builds.
call flutter build web --debug --no-pub --dart-define=FIREBASE_EMULATOR=true --no-web-resources-cdn --no-wasm-dry-run
if errorlevel 1 exit /b 1
popd
call backend\functions\node_modules\.bin\firebase.cmd emulators:exec --project demo-cleanfoodai --only "auth,firestore,functions,hosting" "node backend/functions/scripts/demo-admin.js --serve"
