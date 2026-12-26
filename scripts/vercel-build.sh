#!/usr/bin/env bash
set -euo pipefail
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
sdk="$PWD/.tooling/flutter"
if [[ ! -f "$sdk/bin/flutter" ]]; then
  git clone --depth 1 --branch 3.41.9 https://github.com/flutter/flutter.git "$sdk"
fi
flutter="$sdk/bin/flutter"
if [[ "$OSTYPE" == msys* ]]; then
  flutter="$sdk/bin/flutter.bat"
fi
cd frontend
"$flutter" pub get --enforce-lockfile
"$flutter" build web --release --no-pub --no-web-resources-cdn \
  --dart-define=FIREBASE_EMULATOR=false "${defines[@]}"
