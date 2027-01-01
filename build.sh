#!/bin/sh
# dist/MacScreenAdditions.app dosyasını üretir.
# İmza için .sign-identity dosyasındaki sertifika (adı ya da SHA-1 değeri) kullanılır.
# Dosya yoksa imza geçicidir ve her derlemeden sonra Erişilebilirlik izni yeniden verilmelidir.
set -eu
cd "$(dirname "$0")"
swift build -c release
app=dist/MacScreenAdditions.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/MacScreenAdditions" "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
identity=-
[ -f .sign-identity ] && identity=$(cat .sign-identity)
codesign --force --sign "$identity" "$app"
echo "$app"
