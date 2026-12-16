#!/bin/bash
# Builds both apps into build/. Needs the Xcode Command Line Tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f config/Secrets.swift ]; then
    echo "config/Secrets.swift is missing. Run ./setup-secrets.sh first."
    exit 1
fi

mkdir -p build

build_app() {
    local name="$1" folder="$2" exe="$3" bundle_id="$4"
    local app="build/$name.app"
    echo "Building $name..."
    rm -rf "$app"
    mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
    swiftc -O -swift-version 5 -parse-as-library \
        -target arm64-apple-macos14.0 \
        Sources/Shared/*.swift config/Secrets.swift "Sources/$folder/"*.swift \
        -o "$app/Contents/MacOS/$exe"
    cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$name</string>
    <key>CFBundleDisplayName</key><string>$name</string>
    <key>CFBundleIdentifier</key><string>$bundle_id</string>
    <key>CFBundleExecutable</key><string>$exe</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSAppleEventsUsageDescription</key><string>This app controls PowerPoint, Chrome, Zoom and System Events to set up the service.</string>
</dict>
</plist>
PLIST
    codesign --force --sign - "$app" >/dev/null
    echo "  -> $app"
}

build_app "Sunday Setup (KSM)" SundaySetup SundaySetup org.sttims.av.sundaysetup
build_app "KSM to ESM" KSMtoESM KSMtoESM org.sttims.av.ksmtoesm
echo "Done. Apps are in build/."
