# Sanctuary Keys 88 v7.8.0 — Worship Keys Workstation (PWA · EXE · iOS · APK · VST3)

Unified **v7.8.0** multi-platform suite with **Web/PWA**, **Windows Desktop (.EXE)**, **iOS Capacitor (.IPA)**, **iOS Native SwiftUI ~3 ms CoreMIDI (.IPA)**, **Android (.APK)**, and **DAW Plugin (.VST3)**.

## Highlights in v7.8.0
- **Restored Core Playback, 88-Key Bed & WebMIDI:** Removed a fatal inline-script syntax error (`);`) that prevented the 88-key bed, audio engine, and MIDI scanner from initializing; fixed the `velByte` `ReferenceError` in `triggerNoteOn`; fixed `scanMidiDevicesNow()` overwriting the full channel/transpose/CC MIDI handler; un-nested the header MIDI rescan button; and switched `sw.js` (`sanctuary-keys-88-v780`) to network-first HTML caching.
- **Studio Redesign & Layout Flow:** Neutral dark Netlify-style console (`#0b0f14` canvas, `#11161c` cards, `#32e6e2` teal accent, plus full `ivory` light theme), zero gradients/blur/emoji, system fonts (no external Google Fonts), and the 88-key performance bed positioned directly under the song ribbon above the fold.
- **Repo Verification & Tooling:** Added `tools/check-syntax.mjs`, `tools/smoke-test.mjs` (headless Edge CDP verification of audio signal, 88 keys, pointer/MIDI input, button click sweep, and mobile layout), `tools/sync-web.ps1`, [PRODUCT.md](PRODUCT.md), [DESIGN.md](DESIGN.md), and the `.agents/skills/sanctuary-studio-ui/SKILL.md` project skill.

## Highlights in v7.7.1
- **Stage Deck Re-Layout:** Active Song Ribbon (3-zone grid on desktop), Hero 88-Key Bed, and Mixer sit cleanly at the top of the viewport; Scripture Banner sits slim below the workspace.
- **Cleaner Audio Headroom:** Unity-linear soft-knee ceiling (`±0.80` linear → `±0.98` smooth knee), 2× oversampled WaveShapers, re-staged summing headroom, NaN/Inf guards, drum/pad node cleanup, fixed `wetOnly` chorus/delay routing in the VST3 plugin, and wrapped drum oscillator phases in Swift DSP.
- **3 Scene Preset Layer Fixes:** Fixed `a_lagos` (`rhodesEp` → `shimmerPad`), `a_latin` (`brassSection` → `analogStrings`), and `r_funk` (`brassSection` → `warmOrgan`) in both Web and Native SwiftUI so all 24 scenes select valid Layer B voices.
- **Native SwiftUI Full Parity:** All **165 offline songs**, **8 full-verse hymn sheets**, **24 Studio Scenes**, **12 Primary Voices + Layer B + Split**, **6 Pad Timbres + 8 Progressions**, **16-Step Beat Sequencer (10 patterns, 4 drum kits)**, **5-Ch Mixer + Direct Dry**, **7 Themes**, **4 Languages**, **6 Keyboard Designs**, **Worship Scripture Banner**, **MIDI Channel Filter + Live Monitor**, and **JSON Template Export/Import**.
- **Version-Tracked GitHub Actions (`-v7.7.1.yml`):** Every workflow filename, `run-name`, job title, and uploaded artifact includes `v7.7.1` using Node 24 actions (`checkout@v7`, `setup-node@v7`, `setup-java@v6`, `upload-artifact@v7`, `download-artifact@v8`, `softprops/action-gh-release@v3`).

## Folder Map & Workflows
| Folder | Platform | Versioned Workflow |
| :--- | :--- | :--- |
| `01-PWA-Web-App/` | Web / Safari / Chrome PWA | Direct upload or static host |
| `02-Windows-EXE-Desktop/` | Windows `.EXE` (Installer + Portable) | `.github/workflows/build-all-platforms-v7.7.1.yml` |
| `03-iOS-IPA-App/capacitor-ios/` | iOS Capacitor `.IPA` | `build-ios-ipa-v7.7.1.yml` |
| `03-iOS-IPA-App/native-swift-coremidi/` | iOS Native SwiftUI ~3 ms `.IPA` | `build-native-swift-ipa-v7.7.1.yml` |
| `04-Android-APK-App/` | Android `.APK` | `build-android-apk-v7.7.1.yml` |
| `05-DAW-VST3-Plugin/` | DAW `.VST3` (`Sanctuary Keys 88 FX`) | `build-vst3-plugin-v7.7.1.yml` |
