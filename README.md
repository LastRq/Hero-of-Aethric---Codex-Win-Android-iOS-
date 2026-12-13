# Hero of Aethric — Codex (Windows, Android & iOS)

Native multiplatform Flutter application for **Hero of Aethric / Orna** featuring the Codex, Guild Material Forecast, Celestial Towers, and Interactive Map.

## Platforms

- **Windows**
- **Android**
- **iOS**

> Prebuilt binaries and installers for each platform are published in **GitHub Releases** (build artifacts are intentionally excluded from version control to keep the repository lightweight).

## Development

```bash
flutter pub get
flutter run
```

### Building release artifacts

```bash
# Android APK / App Bundle
flutter build apk --release
flutter build appbundle --release

# Windows
flutter build windows --release

# iOS (macOS + Xcode required)
flutter build ipa --release
```
