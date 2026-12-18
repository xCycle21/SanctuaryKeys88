# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users
- **Primary live-service users:** Church worship keyboardists playing live services (commonly paired with a USB, USB-OTG, or Bluetooth MIDI controller).
- **Primary practice and devotional users:** Home/devotional players and solo worship leaders rehearsing and leading with the offline songbook, pads, metronome, looper, and Synthesia falling-notes studio.
- **Distribution scope:** Serves both as a personal/church-ministry rig for the author and local worship team, and as a publicly distributed workstation for broader English, Filipino/Tagalog, Spanish, and Chinese worship musicians.

## Product Purpose
Sanctuary Keys 88 is an offline-first, all-in-one 88-key worship synthesizer, atmospheric pad workstation, beat sequencer, songbook, practice studio, and DAW effects suite. Success means delivering reliable, zero-buzz, ultra-low-latency live worship performance and devotional practice across web, desktop, and mobile devices without requiring macOS, MainStage, or paid subscriptions.

## Positioning
- **Zero-cost, offline-first all-in-one worship rig:** Replaces pricey laptop rigs and subscriptions with a portable single-file HTML PWA mirrored across desktop and mobile wrappers, alongside native performance companions.
- **Ultra-low-latency hardware performance:** Engineered for live stage responsiveness—Focusrite Scarlett ASIO/WASAPI Exclusive desktop launch flows, ~2.9–3 ms native iOS CoreMIDI/`AVAudioEngine` DSP, 0-sample-latency JUCE VST3 FX processing, and unity-linear soft-knee audio headroom (`±0.80` linear to `±0.98` smooth knee, 2× oversampled WaveShapers, NaN/Inf guards).
- **Built-in multilingual worship songbook and liturgical workflow:** Combines an instrument rig with 165 offline songs (65 Worship EN, 60 Tagalog, 20 Hymns, 20 Contemporary), 8 multi-verse hymn sheets, editable Chords & Lyrics, Setlist management, and a Worship Scripture Banner across `EN`, `TL`, `ES`, and `ZH`.

## Operating Context
- **Live sanctuary and stage use:** Low-light church platforms requiring fast song/key/scene transitions, hardware MIDI routing (channel filter, live monitor, follow transpose, mute internal piano), and dependable offline playback on laptops, tablets, or phones.
- **Home practice and rehearsal:** Solo devotional playing, song learning with the Synthesia falling-notes practice studio, chord progressions, metronome, and loop recording with MP3 export.
- **DAW production integration:** Companion `Sanctuary Keys 88 FX` VST3 plugin used inside Tracktion Waveform, Ableton Live, Reaper, and FL Studio.
- **Multi-target packaging:** Shared web source packaged into PWA, Windows Electron `.EXE`, iOS Capacitor `.IPA`, and Android Capacitor `.APK`, alongside standalone Native SwiftUI iOS and JUCE C++ VST3 builds via GitHub Actions and local build scripts.

## Capabilities and Constraints
- **Shared Web/PWA Stage Deck (`01-PWA-Web-App/index.html`, v7.7.1 Build 600):** Active Song Ribbon, collapsible Setlist Ribbon, 88-key piano bed (with 55%–130% key scaling and 6 keyboard designs), 12 primary voices + Layer B + Split + custom `.sf2`/`.dls` SoundFont loader, 12-key atmospheric worship pads (6 timbres, 8 chord progressions), 16-step beat sequencer (10 patterns, 4 kits, Tap Tempo, Swing), 24 multi-genre Studio Scenes, 5-Channel Mixer + Direct Dry, full FX rack (Swell, Tube Warmth, 3-Band EQ, Chorus, BPM Tape Delay, 4 Reverb styles), DAW Studio Workbench & Loop Group (live waveform, metronome, MP3 export), Synthesia Falling-Notes Practice Studio, Worship Scripture Banner, WebMIDI + JSON template export/import, 7 color themes, 4 languages (`EN`, `TL`, `ES`, `ZH`), and Glass Surface Intensity control.
- **Companion native targets:** Electron Windows Desktop (`02-Windows-EXE-Desktop/`), Capacitor iOS (`03-iOS-IPA-App/capacitor-ios/`), Capacitor Android (`04-Android-APK-App/`), full-parity Native SwiftUI + CoreMIDI iOS app (`03-iOS-IPA-App/native-swift-coremidi/`), and Native JUCE VST3 FX plugin (`05-DAW-VST3-Plugin/`).
- **Durable technical constraints:**
  - Preserve single-file HTML parity across `01-PWA-Web-App/index.html`, `02-Windows-EXE-Desktop/app/index.html`, `03-iOS-IPA-App/capacitor-ios/www/index.html`, and `04-Android-APK-App/www/index.html`.
  - Preserve strict offline-first operation and Content Security Policy (`default-src 'none'`, no external runtime JS dependencies; network access limited to optional SoundFont/catalog/font fetches, with offline service worker caching via `sw.js`). Never weaken production CSP without explicit user consent.
  - Preserve feature parity expectations with the Native SwiftUI iOS app and zero-buzz audio headroom safeguards when evolving workstation capabilities.
- **Open decisions:**
  - Whether to introduce an automated sync step for mirroring `01-PWA-Web-App/index.html` into the Electron and Capacitor wrapper folders.
  - Whether to adopt a formal accessibility standard target (e.g., WCAG level) beyond current controls.

## Brand Commitments
- **Product names:** `Sanctuary Keys 88` (short name: `Sanctuary 88`; companion DAW plugin: `Sanctuary Keys 88 FX`; bundle/app ID: `com.sanctuarykeys.worship88`).
- **Existing brand assets:** `01-PWA-Web-App/icons/icon-192.png`, `01-PWA-Web-App/icons/icon-512.png`, `01-PWA-Web-App/icons/apple-touch-icon.png`, `02-Windows-EXE-Desktop/build/icon.ico`, `02-Windows-EXE-Desktop/build/icon.png`.
- **Product terminology and identity:** Stage Deck, Studio Scenes, Direct Dry, Worship Scripture Banner, and multilingual worship support (`EN`, `TL`, `ES`, `ZH`).

## Evidence on Hand
- **Repository documentation and manifests:** `README-ALL-PLATFORMS.md`, `01-PWA-Web-App/manifest.json`, `01-PWA-Web-App/sw.js`, `02-Windows-EXE-Desktop/package.json`, `03-iOS-IPA-App/native-swift-coremidi/README-NATIVE-IOS.md`, `04-Android-APK-App/README-ANDROID-APK.md`, `05-DAW-VST3-Plugin/README-VST3-DAW-PLUGIN.md`.
- **Bundled offline product content:** 165 offline songs (65 EN Worship, 60 Tagalog, 20 Hymns, 20 Contemporary), 8 full-verse hymn sheets, 24 studio scenes, 6 pad timbres, 8 chord progressions, 10 beat patterns, and 4 drum kits in `01-PWA-Web-App/index.html` and `03-iOS-IPA-App/native-swift-coremidi/Sources/`.
- **Absences not to fabricate:** No user testimonials, press mentions, adoption/download counts, store ratings, or paid pricing tiers exist in the repository; never invent them.

## Product Principles
1. **Stage-First Reliability:** Every interaction and audio path must stay dependable under live worship pressure—offline-capable, glitch-free headroom, and quick transitions between songs, keys, and scenes.
2. **Zero-Barrier Rig Access:** Deliver a complete worship workstation without requiring macOS, MainStage, paid subscriptions, or external cloud runtimes.
3. **Single-Source Parity:** Keep the shared single-file web application synchronized across PWA, Electron desktop, and Capacitor mobile targets while respecting companion native iOS and VST3 parity.
4. **Multilingual Worship Integration:** Treat the English, Tagalog, Spanish, and Chinese songbook, hymns, and scripture workflow as core instrument capabilities rather than bolted-on extras.
5. **Unified Live & Practice Craft:** Support both live-service keyboardists (MIDI routing, mixer, pads, setlists) and solo/devotional learners (Synthesia practice studio, metronome, looper) coherently in one deck.

## Accessibility & Inclusion
- **Observed support in codebase:** Semantic landmarks and `aria-label` attributes on interactive controls, `aria-live="polite"` on the Active Song Ribbon, adjustable piano key scaling (55%–130%), Glass Surface Intensity toggle (`data-glass="reduced"`), 7 color themes, and 4 UI languages (`EN`, `TL`, `ES`, `ZH`).
- **Open decision:** Formal accessibility compliance level and assistive-technology targets are not yet specified.
