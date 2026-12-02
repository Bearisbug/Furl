#!/bin/zsh
set -e
cd "${0:A:h}"
APP=build/Furl.app
rm -rf $APP
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
swiftc -O -wmo -target "$(uname -m)-apple-macos13.0" main.swift -o $APP/Contents/MacOS/Furl
cp Info.plist $APP/Contents/
cp brand/releases/1.0.0/Furl.icns $APP/Contents/Resources/
codesign --force -s - $APP
echo "built $PWD/$APP"
