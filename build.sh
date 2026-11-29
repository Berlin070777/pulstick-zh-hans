#!/bin/bash
set -e

cd "$(dirname "$0")"

# SwiftUI のマクロ（@State 等）は CommandLineTools だけではビルドできないため、
# xcode-select が CLT を指していても Xcode があればそちらを使う
if [ -z "$DEVELOPER_DIR" ] && [ -d /Applications/Xcode.app ] \
    && [[ "$(xcode-select -p)" == *CommandLineTools* ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

# UNIVERSAL=1 で Apple Silicon と Intel の両方で動くバイナリを作る（配布用。ビルドは遅くなる）
if [ -n "$UNIVERSAL" ]; then
    echo "Building Paulin节拍 (universal)..."
    swift build -c release --arch arm64 --arch x86_64
    BINARY="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/Pulstick"
else
    echo "Building Paulin节拍..."
    swift build -c release
    BINARY=".build/release/Pulstick"
fi

APP_BUNDLE="./build/Paulin节拍.app"
CONTENTS="$APP_BUNDLE/Contents"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"

cp Resources/Info.plist "$CONTENTS/Info.plist"
cp -R Resources/*.lproj "$CONTENTS/Resources/"
cp Resources/AppIcon.icns "$CONTENTS/Resources/"
cp "$BINARY" "$CONTENTS/MacOS/Pulstick"
chmod +x "$CONTENTS/MacOS/Pulstick"

# アドホック署名でバンドル全体（Info.plist やリソース）を封印する。
# 署名がないと、ダウンロードした zip から開いたときに「壊れている」と表示されることがある
codesign --force --deep --sign - "$APP_BUNDLE"

echo ""
echo "Build complete: $APP_BUNDLE"
echo "Run with: open '$APP_BUNDLE'"
