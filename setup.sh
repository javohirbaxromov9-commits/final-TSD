#!/usr/bin/env bash
# Run on a Mac with Xcode 16+, Node 18+ and CocoaPods installed:
#   brew install node cocoapods
set -euo pipefail
cd "$(dirname "$0")"

npm install

if [ ! -d ios ]; then
  npx cap add ios
fi

PLIST="ios/App/App/Info.plist"
set_plist() {
  /usr/libexec/PlistBuddy -c "Delete :$1" "$PLIST" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :$1 string $2" "$PLIST"
}
set_plist NSCameraUsageDescription "Kamera shtrix-kodlarni skanerlash uchun kerak."
set_plist NSPhotoLibraryUsageDescription "Rasm tanlash uchun galereyaga kirish kerak."
set_plist NSPhotoLibraryAddUsageDescription "Rasmlarni saqlash uchun ruxsat kerak."

# ML Kit barcode scanning needs iOS 15.5+
perl -pi -e "s/platform :ios, '[0-9.]+'/platform :ios, '15.5'/" ios/App/Podfile
perl -pi -e 's/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;/IPHONEOS_DEPLOYMENT_TARGET = 15.5;/g' ios/App/App.xcodeproj/project.pbxproj

npx cap sync ios
echo
echo "Tayyor. Xcode ochilmoqda..."
if [ -z "${CI:-}" ]; then npx cap open ios; fi
