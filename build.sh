#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
app_bundle="$repo_root/.build/GlassKit Playground.app"
app_contents="$app_bundle/Contents"
package_version=""

IFS= read -r package_version < "$repo_root/VERSION"

# Release, so the Playground moves as smoothly as an app that ships GlassKit.
swift build --package-path "$repo_root/Playground" --configuration release

playground_bin_dir="$(swift build --package-path "$repo_root/Playground" --configuration release --show-bin-path)"
playground_executable="$playground_bin_dir/GlassKitPlayground"

if [[ ! -x "$playground_executable" ]]; then
    echo "Playground executable was not produced: $playground_executable" >&2
    exit 1
fi

rm -rf "$app_bundle"
mkdir -p "$app_contents/MacOS" "$app_contents/Resources"
install -m 755 "$playground_executable" "$app_contents/MacOS/GlassKitPlayground"

# The strings belong in Contents/Resources: at the top of the app they break signing.
cp -R "$playground_bin_dir/GlassKitPlayground_GlassKitPlayground.bundle" "$app_contents/Resources/"

info_plist="$app_contents/Info.plist"
plutil -create xml1 "$info_plist"
plutil -insert CFBundleDevelopmentRegion -string en "$info_plist"
plutil -insert CFBundleExecutable -string GlassKitPlayground "$info_plist"
plutil -insert CFBundleIdentifier -string dev.tukuyomi.GlassKitPlayground "$info_plist"
plutil -insert CFBundleInfoDictionaryVersion -string 6.0 "$info_plist"
plutil -insert CFBundleName -string "GlassKit Playground" "$info_plist"
plutil -insert CFBundlePackageType -string APPL "$info_plist"
plutil -insert CFBundleShortVersionString -string "$package_version" "$info_plist"
plutil -insert CFBundleLocalizations -json '["en", "ja"]' "$info_plist"
plutil -insert CFBundleVersion -string "$package_version" "$info_plist"
plutil -insert LSMinimumSystemVersion -string 15.0 "$info_plist"
plutil -insert NSHighResolutionCapable -bool true "$info_plist"
plutil -insert NSPrincipalClass -string NSApplication "$info_plist"

codesign --force --sign - "$app_bundle"
echo "Built $app_bundle"
