#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=4.3-stable
base="https://github.com/godotengine/godot/releases/download/$version"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fSL --retry 3 "$base/Godot_v${version}_linux.x86_64.zip" -o "$tmp/godot.zip"
unzip -q "$tmp/godot.zip" -d "$tmp"
godot="$tmp/Godot_v${version}_linux.x86_64"
chmod +x "$godot"
curl -fSL --retry 3 "$base/Godot_v${version}_export_templates.tpz" -o "$tmp/templates.zip"
mkdir -p "$HOME/.local/share/godot/export_templates/4.3.stable" build/web
unzip -q "$tmp/templates.zip" 'templates/web_nothreads_release.zip' -d "$tmp"
cp "$tmp/templates/web_nothreads_release.zip" "$HOME/.local/share/godot/export_templates/4.3.stable/"
"$godot" --headless --editor --path . --import 2>&1 | tee "$tmp/import.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$tmp/import.log"; then exit 1; fi
"$godot" --headless --path . --export-release Web build/web/index.html
test -s build/web/index.html
test -s build/web/index.wasm
find build/web -type f -size +26214400c -print > "$tmp/oversized"
if test -s "$tmp/oversized"; then cat "$tmp/oversized"; echo "Cloudflare asset limit exceeded"; exit 1; fi
