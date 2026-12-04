#!/bin/bash
# 在 macOS + Xcode 上一键出未签名 IPA。用法：bash build-unsigned-ipa.sh
set -euo pipefail
cd "$(dirname "$0")"

echo "== 1. 编译（未签名） =="
xcodebuild \
  -project TDSCarKit.xcodeproj \
  -scheme TDSCarKit \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  ENABLE_BITCODE=NO \
  build

APP="build/Build/Products/Release-iphoneos/TDSCarKit.app"
[ -d "$APP" ] || { echo "找不到产物：$APP"; exit 1; }

echo "== 2. 打包 IPA =="
VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Info.plist")
BUILD=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$APP/Info.plist")
OUT="CarWithin-${VER}-${BUILD}-ds625x-unsigned.ipa"
rm -rf Payload "$OUT"
mkdir -p Payload
cp -R "$APP" Payload/
zip -qry "$OUT" Payload
rm -rf Payload
echo "完成：$(pwd)/$OUT"
echo "签名：Sideloadly / AltStore / 爱思助手导入即可（Bundle ID local.tds.carkit 可覆盖旧版）"
