#!/usr/bin/env bash
set -euo pipefail
stage="locating project"
trap 'echo "Build failed during $stage (line $LINENO, exit $?)" >&2' ERR
echo "Starting CleanFoodAI Flutter Web build"
cd "$(dirname "$0")/.."

defines=()
missing=()
for name in FIREBASE_PROJECT_ID FIREBASE_API_KEY FIREBASE_APP_ID FIREBASE_SENDER_ID; do
  value="${!name:-}"
  if [[ -z "${value//[[:space:]]/}" ]]; then
    missing+=("$name")
  else
    defines+=("--dart-define=$name=$value")
  fi
done
if (( ${#missing[@]} )); then
  echo "Missing Firebase Web variables: ${missing[*]}" >&2
  exit 1
fi
if [[ "${FIREBASE_EMULATOR:-false}" != false ]]; then
  echo "Set FIREBASE_EMULATOR=false for Vercel." >&2
  exit 1
fi

export CI=true
stage="checking Flutter prerequisites"
if [[ "$OSTYPE" == linux* ]]; then
  for tool in git curl unzip find; do
    if ! command -v "$tool" >/dev/null; then
      package="$tool"
      if [[ "$tool" == find ]]; then package=findutils; fi
      echo "Missing $tool. Installing $package for Flutter."
      if [[ "${VERCEL:-}" != 1 ]] || ! command -v dnf >/dev/null; then
        echo "Install $package before running this build." >&2
        exit 1
      fi
      dnf install -y "$package"
      command -v "$tool" >/dev/null
    fi
  done
fi
stage="installing Flutter 3.41.9"
sdk="$PWD/.tooling/flutter"
if [[ ! -f "$sdk/bin/flutter" ]]; then
  git clone --depth 1 --branch 3.41.9 https://github.com/flutter/flutter.git "$sdk"
fi
export PATH="$sdk/bin:$PATH"
flutter="$sdk/bin/flutter"
if [[ "$OSTYPE" == msys* ]]; then
  flutter="$sdk/bin/flutter.bat"
fi
echo "Checking Flutter SDK"
"$flutter" --version
stage="resolving Flutter dependencies"
cd frontend
"$flutter" pub get --enforce-lockfile
stage="compiling Flutter Web"
"$flutter" build web --release --no-pub --no-web-resources-cdn \
  --dart-define=FIREBASE_EMULATOR=false "${defines[@]}"
