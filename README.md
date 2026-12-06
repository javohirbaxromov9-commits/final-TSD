# Picker A — iOS (Capacitor)

APK (`PickerApp_05_25.apk`) tahlilidan olingan iOS versiyasi. Ilova — `https://wms-picker.eu.cloudretail.tech?cap=true`
saytini ochuvchi Capacitor qobig'i; iOS uchun native qismlar shu loyihada.

## Talablar (Mac)
- Xcode 16+ (App Store'dan)
- `brew install node cocoapods`
- Apple Developer akkaunti (qurilmada sinash uchun bepul akkaunt ham yetadi; TestFlight/App Store uchun pullik)

## Ishga tushirish
```bash
cd PickerApp-iOS
./setup.sh
```
Skript: `npm install` → `cap add ios` → Info.plist (kamera ruxsatlari) → iOS 15.5 target → `cap sync` → Xcode'ni ochadi.

## Xcode'da
1. Chap tomonda **App** loyihasi → **Signing & Capabilities** → o'z **Team**'ingizni tanlang.
2. Kerak bo'lsa **Bundle Identifier** ni o'zgartiring (hozir `net.yandex.lavka.wms.cap`; Apple'da band bo'lsa, boshqasini yozing).
3. iPhone'ni ulang → Run (▶). Tarqatish uchun: Product → Archive → TestFlight.

## Android'dan farqlar
| Android | iOS |
|---|---|
| `scanner` plagin (Zebra/Honeywell apparat skaner) | `plugins/lavka-native-plugins` — doim "soft" (kamera) rejim |
| `Installer` plagin (APK o'zi yangilash) | stub: "unavailable" qaytaradi. Yangilash TestFlight/App Store orqali |
| ML Kit barcode, camera, haptics, device, filesystem, app, splash | Xuddi shu rasmiy plaginlar iOS versiyasi |

## Ikonka va splash
iOS uchun 1024×1024 PNG ikonka kerak. `assets/icon-only.png` (1024×1024) qo'yib:
```bash
npm i -D @capacitor/assets && npx capacitor-assets generate --ios
```

## Eslatma
- Versiyalar (`^7`) tarmoqsiz muhitda tekshirilmagan; `npm install` xato bersa, versiyani moslang.
- Sayt `scanner.info()` dagi `webViewName` yoki `scanner.version()` ni tekshirsa, iOS'da kutilmagan xatti-harakat bo'lishi mumkin — shunda sayt dasturchilariga aytish kerak.

## Mac'siz: GitHub Actions orqali imzolanmagan .ipa
1. GitHub'da yangi repo oching va shu papkani yuklang (`git init && git add . && git commit -m init && git push`).
2. Repo → **Actions** → **Build unsigned IPA** → **Run workflow**.
3. 10-15 daqiqadan keyin run sahifasidagi **Artifacts** ichidan `PickerA-unsigned-ipa` ni yuklab oling.
4. Olingan `PickerA-unsigned.ipa` ni o'z sertifikatingiz bilan imzolang (Sideloadly, AltStore, `fastlane resign`, yoki Apple Configurator va hokazo).

## Kamera tugmasi
Ilova ustida sariq suzuvchi tugma chiqadi (barmoq bilan siljitish mumkin). Bosilganda kamera ochiladi,
o'qilgan kod sahifadagi faol input maydoniga yoziladi va Enter yuboriladi.
Enter kerak bo'lmasa: `CameraButtonPlugin.swift` ichida `sendEnterAfterScan = false` qiling.
