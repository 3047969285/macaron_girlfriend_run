#!/bin/zsh
set -eu
cd "${0:A:h}"
if [[ ! -f build/web/main.dart.js ]]; then
  export PATH="${FLUTTER_ROOT:-$HOME/development/flutter}/bin:$PATH"
  python3 scripts/build_web_release.py
fi
exec python3 scripts/play_local.py
