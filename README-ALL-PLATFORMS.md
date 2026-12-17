# Sanctuary Keys 88 v6.0.3 — Stage Deck Major Release (PWA · EXE · iOS · APK · VST3)

Unified **v6.0.3 (Build 600)** multi-platform suite with full feature parity across **Web/PWA**, **Windows Desktop (.EXE)**, **iOS Capacitor (.IPA)**, **iOS Native SwiftUI ~3 ms CoreMIDI (.IPA)**, **Android (.APK)**, and **DAW Plugin (.VST3)**.

## Highlights in v6.0.3
- **Stage Deck Re-Layout:** Active Song Ribbon (3-zone grid on desktop), Hero 88-Key Bed, and Mixer sit cleanly at the top of the viewport; Scripture Banner sits slim below the workspace.
- **Cleaner Audio Headroom:** Unity-linear soft-knee ceiling (`±0.80` linear → `±0.98` smooth knee), 2× oversampled WaveShapers, re-staged summing headroom, NaN/Inf guards, drum/pad node cleanup, fixed `wetOnly` chorus/delay routing in the VST3 plugin, and wrapped drum oscillator phases in Swift DSP.
- **3 Scene Preset Layer Fixes:** Fixed `a_lagos` (`rhodesEp` → `shimmerPad`), `a_latin` (`brassSection` → `analogStrings`), and `r_funk` (`brassSection` → `warmOrgan`) in both Web and Native SwiftUI so all 24 scenes select valid Layer B voices.
- **Native SwiftUI Full Parity:** All **165 offline songs**, **8 full-verse hymn sheets**, **24 Studio Scenes**, **12 Primary Voices + Layer B + Split**, **6 Pad Timbres + 8 Progressions**, **16-Step Beat Sequencer (10 patterns, 4 drum kits)**, **5-Ch Mixer + Direct Dry**, **7 Themes**, **4 Languages**, **6 Keyboard Designs**, **Worship Scripture Banner**, **MIDI Channel Filter + Live Monitor**, and **JSON Template Export/Import**.
- **Version-Tracked GitHub Actions (`-v6.0.3.yml`):** Every workflow filename, `run-name`, job title, and uploaded artifact includes `v6.0.3` using Node 24 actions (`checkout@v7`, `setup-node@v7`, `setup-java@v6`, `upload-artifact@v7`, `download-artifact@v8`, `softprops/action-gh-release@v3`).

## Folder Map & Workflows
| Folder | Platform | Versioned Workflow |
| :--- | :--- | :--- |
| `01-PWA-Web-App/` | Web / Safari / Chrome PWA | Direct upload or static host |
| `02-Windows-EXE-Desktop/` | Windows `.EXE` (Installer + Portable) | `.github/workflows/build-all-platforms-v6.0.3.yml` |
| `03-iOS-IPA-App/capacitor-ios/` | iOS Capacitor `.IPA` | `build-ios-ipa-v6.0.3.yml` |
| `03-iOS-IPA-App/native-swift-coremidi/` | iOS Native SwiftUI ~3 ms `.IPA` | `build-native-swift-ipa-v6.0.3.yml` |
| `04-Android-APK-App/` | Android `.APK` | `build-android-apk-v6.0.3.yml` |
| `05-DAW-VST3-Plugin/` | DAW `.VST3` (`Sanctuary Keys 88 FX`) | `build-vst3-plugin-v6.0.3.yml` |
