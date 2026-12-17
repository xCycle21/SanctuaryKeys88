# Sanctuary Keys 88 FX v6.0.3 — Native VST3 Plugin for Tracktion Waveform & DAWs

Drop Sanctuary Keys 88's full worship effects chain (**Swell Filter with MIDI CC1/CC11**, **Tube Warmth**, **3-Band Console EQ**, **Analog Chorus**, **DAW-Tempo-Synced Tape Delay**, and **Cathedral Reverb**) directly onto any track inside **Tracktion Waveform**, **Ableton Live**, **Reaper**, or **FL Studio** with **0 samples of added plugin latency** under Focusrite ASIO.

## Option 1: Build `.vst3` Automatically in the Cloud via GitHub Actions (No Visual Studio Required)
1. Extract `Sanctuary-Keys-88-FX-VST3-Plugin-Builder.zip` and push all files to a new GitHub repository (ensure `.github/workflows/build-vst3-plugin-v6.0.3.yml` and `CMakeLists.txt` are at the root).
2. Open the **Actions** tab -> **Build Sanctuary Keys 88 FX VST3 Plugin (Windows & macOS)** -> **Run workflow**.
3. Download **`SanctuaryKeys88FX-Windows-VST3`** from **Artifacts** and extract `Sanctuary Keys 88 FX.vst3` into:
   `C:\Program Files\Common Files\VST3\`
4. In **Tracktion Waveform**, go to **Settings -> Plugins -> Scanning and Sorting -> Scan for New or Updated VST3 Plugins**, then drag **Sanctuary Keys 88 FX** onto your piano, guitar, or synth track.

## Option 2: Build `.vst3` Locally on Windows
1. Install **CMake 3.22+** and **Visual Studio 2022 Community / Build Tools** ("Desktop development with C++").
2. Double-click **`BUILD-VST3-WINDOWS.bat`**.
3. Copy `build\SanctuaryKeys88FX_artefacts\Release\VST3\Sanctuary Keys 88 FX.vst3` into `C:\Program Files\Common Files\VST3\` and rescan plugins in Waveform.
