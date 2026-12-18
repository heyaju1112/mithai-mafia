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
"$godot" --headless --path . --export-release Web build/web/index.html 2>&1 | tee "$tmp/export.log"
if grep -F 'Storing File: res://assets/video/startup_intro.ogv' "$tmp/export.log"; then echo "Native intro unexpectedly included in web export"; exit 1; fi
test -s build/web/index.html
test -s build/web/index.wasm
cp assets/video/startup-intro.mp4 build/web/startup-intro.mp4
cp scripts/intro-player.js build/web/intro-player.js

# Store compressed engine bytes in bounded, content-versioned static assets.
python3 - <<'PY'
from pathlib import Path
import gzip, hashlib, json
root = Path("build/web")
wasm = root / "index.wasm"
raw = wasm.read_bytes()
assert raw.startswith(b"\x00asm"), "Invalid WebAssembly export"
packed = gzip.compress(raw, compresslevel=6, mtime=0)
tag = hashlib.sha256(raw).hexdigest()[:16]
parts = []
for offset in range(0, len(packed), 16*1024*1024):
    name = f"engine-{tag}-{len(parts)}.bin"
    (root / name).write_bytes(packed[offset:offset+16*1024*1024])
    parts.append(name)
assert gzip.decompress(b"".join((root / p).read_bytes() for p in parts)) == raw
loader = r"""
(() => {
  const originalFetch = window.fetch.bind(window);
  const parts = __PARTS__;
  const expectedSize = __SIZE__;
  let engineBytes;
  window.fetch = async (input, init) => {
    const url = new URL(input instanceof Request ? input.url : String(input), document.baseURI);
    if (url.origin !== location.origin || !url.pathname.endsWith('/index.wasm')) {
      return originalFetch(input, init);
    }
    if (!engineBytes) {
      engineBytes = (async () => {
        const buffers = await Promise.all(parts.map(async name => {
          const response = await originalFetch(new URL(name, document.baseURI));
          if (!response.ok) throw new Error('Engine download failed: ' + response.status);
          return response.arrayBuffer();
        }));
        const stream = new Blob(buffers).stream().pipeThrough(new DecompressionStream('gzip'));
        const bytes = await new Response(stream).arrayBuffer();
        if (bytes.byteLength !== expectedSize) throw new Error('Engine size mismatch');
        return bytes;
      })().catch(error => { engineBytes = undefined; throw error; });
    }
    return new Response(await engineBytes, {headers: {
      'Content-Type': 'application/wasm',
      'Content-Length': String(expectedSize)
    }});
  };
})();
""".replace("__PARTS__", json.dumps(parts)).replace("__SIZE__", str(len(raw)))
(root / "engine-loader.js").write_text(loader)
html = root / "index.html"
text = html.read_text()
assert "</head>" in text
intro_tag = hashlib.sha256((root / "intro-player.js").read_bytes()).hexdigest()[:16]
text = text.replace("</head>", f'<script src="intro-player.js?v={intro_tag}"></script>\n<script src="engine-loader.js"></script>\n</head>', 1)
# Begin video playback before downloading/initializing the Godot engine.
import re
text, starts = re.subn(r'(<body\b[^>]*>)', r'\1<script>window.MittaiIntro && window.MittaiIntro.startEarly();</script>', text, count=1, flags=re.IGNORECASE)
assert starts == 1, "Missing web shell body"
html.write_text(text)
# Guard against accidentally downloading the separate native intro in the web PCK.
print(f"Web game pack: {(root / 'index.pck').stat().st_size} bytes; native intro excluded")
wasm.unlink()
print(f"WebAssembly: {len(raw)} bytes -> {len(packed)} compressed bytes in {len(parts)} part(s); round-trip verified")
PY

find build/web -type f -size +26214400c -print > "$tmp/oversized"
if test -s "$tmp/oversized"; then cat "$tmp/oversized"; echo "Cloudflare asset limit exceeded"; exit 1; fi
