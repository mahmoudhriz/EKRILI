#!/usr/bin/env bash
# Construit la version web d'EKRILI sur les serveurs de Render.
# Render n'a pas Flutter : on le télécharge une fois, puis Render le garde en cache.
set -euo pipefail

FLUTTER_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/flutter"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "Installation de Flutter (${FLUTTER_VERSION:-stable})…"
  git clone --depth 1 --branch "${FLUTTER_VERSION:-stable}" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"

flutter --version
flutter config --enable-web --no-analytics

# Le mode démo se règle depuis Render (variable DEMO_MODE), sans toucher au code.
if [ -n "${DEMO_MODE:-}" ]; then
  sed -i "s/^DEMO_MODE=.*/DEMO_MODE=${DEMO_MODE}/" assets/config/app.env
fi

flutter pub get
flutter build web --release
echo "Version web prête dans build/web"
