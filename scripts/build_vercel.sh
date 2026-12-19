#!/usr/bin/env bash
set -euo pipefail

# Vercel builds on Linux. Set FLUTTER_REF to a compatible release tag
# to reproduce a particular Flutter SDK (the default is stable).
cd "$(dirname "$0")/.."
export CI=true
export FLUTTER_SUPPRESS_ANALYTICS=true
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
sdk_dir="$work_dir/flutter"
git clone --depth 1 --branch "${FLUTTER_REF:-stable}" \
  https://github.com/flutter/flutter.git "$sdk_dir"
export PATH="$sdk_dir/bin:$PATH"
flutter --version
flutter pub get

# Generate the matching WebAssembly SQLite engine and its worker.
dart run sqflite_common_ffi_web:setup
test -s web/sqlite3.wasm
test -s web/sqflite_sw.js

flutter build web --release --base-href /

# Fail the deployment rather than publish a page without SQLite.
test -s build/web/index.html
test -s build/web/sqlite3.wasm
test -s build/web/sqflite_sw.js
