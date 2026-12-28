#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${APP_DIR:-/Applications}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
APP_NAME="Markdown B.app"
APP_BUNDLE="$APP_DIR/$APP_NAME"
ICNS_PATH="$ROOT/assets/AppIcon.icns"

BLOOD_BIN="$(command -v blood || true)"
if [ -z "$BLOOD_BIN" ] && [ -x "$HOME/.blood/bin/blood" ]; then
    BLOOD_BIN="$HOME/.blood/bin/blood"
fi
if [ -z "$BLOOD_BIN" ]; then
    echo "error: blood compiler not found in PATH or \$HOME/.blood/bin/blood" >&2
    exit 1
fi

echo "==> Building markdown-b..."
(cd "$ROOT" && "$BLOOD_BIN" build markdown_b.main -o "$ROOT/markdown-b")

if [ ! -f "$ICNS_PATH" ]; then
    echo "==> Generating AppIcon.icns..."
    swift "$ROOT/scripts/make_icon.swift"
fi

echo "==> Installing $APP_BUNDLE..."
mkdir -p "$APP_DIR" "$BIN_DIR"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"

cp "$ROOT/markdown-b" "$APP_BUNDLE/Contents/MacOS/markdown-b"
chmod +x "$APP_BUNDLE/Contents/MacOS/markdown-b"
cp "$ICNS_PATH" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

cat > "$APP_BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Markdown B</string>
    <key>CFBundleDisplayName</key>
    <string>Markdown B</string>
    <key>CFBundleIdentifier</key>
    <string>com.markdownb.app</string>
    <key>CFBundleExecutable</key>
    <string>markdown-b</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeName</key>
            <string>Markdown Document</string>
            <key>CFBundleTypeRole</key>
            <string>Editor</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
            <key>CFBundleTypeExtensions</key>
            <array>
                <string>md</string>
                <string>markdown</string>
            </array>
            <key>LSItemContentTypes</key>
            <array>
                <string>net.daringfireball.markdown</string>
                <string>public.plain-text</string>
            </array>
        </dict>
    </array>
</dict>
</plist>
PLIST

ln -sf "$APP_BUNDLE/Contents/MacOS/markdown-b" "$BIN_DIR/markdown-b"
touch "$APP_BUNDLE"

echo ""
echo "Installed!"
echo "  App: $APP_BUNDLE"
echo "  CLI: $BIN_DIR/markdown-b"
echo ""
echo "Launch with:"
echo "  open -a \"Markdown B\""
echo "  markdown-b nota.md"
