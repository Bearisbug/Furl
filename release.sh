#!/bin/zsh
# 编译通用二进制，用 Developer ID 签名、公证、staple，产出 build/Furl-<版本>.zip。
# 必需的环境变量：
#   FURL_SIGN_IDENTITY  Developer ID Application 证书的 SHA-1 指纹
#   NOTARY_KEY_PATH     App Store Connect API 密钥 .p8 的路径
#   NOTARY_KEY_ID       该密钥的 Key ID
#   NOTARY_ISSUER       团队的 Issuer ID
# 可选：FURL_KEYCHAIN   证书所在的钥匙串（不在默认搜索列表时指定）
set -euo pipefail
umask 022  # 产物要给所有用户可读可执行，不沿用调用方更严的 umask
cd "${0:A:h}"
: ${FURL_SIGN_IDENTITY:?} ${NOTARY_KEY_PATH:?} ${NOTARY_KEY_ID:?} ${NOTARY_ISSUER:?}

VERSION=$(plutil -extract CFBundleShortVersionString raw Info.plist)
APP=build/Furl.app
rm -rf build
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
for arch in arm64 x86_64; do
  swiftc -O -wmo -target $arch-apple-macos13.0 main.swift -o build/Furl-$arch
done
lipo -create build/Furl-arm64 build/Furl-x86_64 -output $APP/Contents/MacOS/Furl
rm build/Furl-arm64 build/Furl-x86_64
cp Info.plist $APP/Contents/
cp brand/releases/1.0.0/Furl.icns $APP/Contents/Resources/

keychain=()
[[ -n ${FURL_KEYCHAIN:-} ]] && keychain=(--keychain "$FURL_KEYCHAIN")
codesign --force --options runtime --timestamp --sign "$FURL_SIGN_IDENTITY" $keychain $APP
codesign --verify --strict --verbose=2 $APP

ditto -c -k --keepParent $APP build/notarize.zip
xcrun notarytool submit build/notarize.zip --key "$NOTARY_KEY_PATH" --key-id "$NOTARY_KEY_ID" \
  --issuer "$NOTARY_ISSUER" --wait --output-format json > build/notary.json
STATUS=$(plutil -extract status raw build/notary.json)
if [[ $STATUS != Accepted ]]; then
  xcrun notarytool log "$(plutil -extract id raw build/notary.json)" --key "$NOTARY_KEY_PATH" \
    --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER"
  echo "公证未通过：$STATUS" >&2
  exit 1
fi

xcrun stapler staple $APP
xcrun stapler validate $APP
spctl --assess --type execute --verbose=2 $APP
rm build/notarize.zip
ditto -c -k --keepParent $APP build/Furl-$VERSION.zip
echo "built $PWD/build/Furl-$VERSION.zip"
