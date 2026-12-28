#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/frontend"
[[ "$(uname -s)" == Darwin ]] || { echo "macOS with Xcode is required"; exit 1; }
flutter pub get
if [[ "${1:-}" == "--check" ]]; then
  flutter build ios --release --no-codesign
  exit
fi
case "${1:-development}" in
  development|ad-hoc|app-store) method="${1:-development}";;
  *) echo "Use --check, development, ad-hoc or app-store"; exit 2;;
esac
flutter build ipa --release --export-method "$method"
ls -lh build/ios/ipa/*.ipa
