import SwiftUI
import UniformTypeIdentifiers
import UIKit

private enum StudioTab: String, CaseIterable, Identifiable {
    case pads, keysFX, beats, songbook, setlist
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .pads: return "waveform.path.ecg"
        case .keysFX: return "slider.horizontal.3"
        case .beats: return "metronome.fill"
        case .songbook: return "music.note.list"
        case .setlist: return "list.bullet.rectangle"
        }
    }
    func title(for lang: StudioLanguage) -> String {
        switch self {
        case .pads: return lang.tabPads
        case .keysFX: return lang.tabKeys
        case .beats: return lang.tabBeats
        case .songbook: return lang.tabSongs
        case .setlist: return lang.tabSetlist
        }
    }
}

enum PianoKeyDesign: String, CaseIterable, Identifiable {
    case classicIvory = "Classic Ivory"
    case obsidianDark = "Obsidian Dark"
    case concertGrand = "Concert Grand"
    case neonSynth = "Neon Synth"
    case walnutWood = "Walnut Wood"
    case pearlMinimal = "Pearl Minimal"

    var id: String { rawValue }
    var shortLabel: String {
        switch self {
        case .classicIvory: return "Ivory"
        case .obsidianDark: return "Obsidian"
        case .concertGrand: return "Grand"
        case .neonSynth: return "Neon"
        case .walnutWood: return "Walnut"
        case .pearlMinimal: return "Pearl"
        }
    }
    var whiteTop: Color {
        switch self {
        case .classicIvory: return Color(red: 0.99, green: 0.985, blue: 0.97)
        case .obsidianDark: return Color(red: 0.16, green: 0.175, blue: 0.22)
        case .concertGrand: return Color(red: 0.97, green: 0.95, blue: 0.90)
        case .neonSynth: return Color(red: 0.11, green: 0.14, blue: 0.24)
        case .walnutWood: return Color(red: 0.96, green: 0.92, blue: 0.84)
        case .pearlMinimal: return Color(red: 0.97, green: 0.98, blue: 0.99)
        }
    }
    var whiteBottom: Color {
        switch self {
        case .classicIvory: return Color(white: 0.88)
        case .obsidianDark: return Color(red: 0.08, green: 0.09, blue: 0.12)
        case .concertGrand: return Color(red: 0.86, green: 0.82, blue: 0.74)
        case .neonSynth: return Color(red: 0.05, green: 0.07, blue: 0.14)
        case .walnutWood: return Color(red: 0.84, green: 0.77, blue: 0.65)
        case .pearlMinimal: return Color(red: 0.89, green: 0.91, blue: 0.94)
        }
    }
    var whiteBorder: Color {
        switch self {
        case .classicIvory: return Color.black.opacity(0.42)
        case .obsidianDark: return Color(red: 0.83, green: 0.68, blue: 0.22).opacity(0.32)
        case .concertGrand: return Color(red: 0.22, green: 0.12, blue: 0.08).opacity(0.50)
        case .neonSynth: return Color.cyan.opacity(0.42)
        case .walnutWood: return Color(red: 0.34, green: 0.20, blue: 0.10).opacity(0.52)
        case .pearlMinimal: return Color(white: 0.72)
        }
    }
    var blackTop: Color {
        switch self {
        case .classicIvory: return Color(white: 0.22)
        case .obsidianDark: return Color(red: 0.07, green: 0.08, blue: 0.10)
        case .concertGrand: return Color(red: 0.18, green: 0.13, blue: 0.11)
        case .neonSynth: return Color(red: 0.09, green: 0.05, blue: 0.18)
        case .walnutWood: return Color(red: 0.24, green: 0.14, blue: 0.08)
        case .pearlMinimal: return Color(red: 0.24, green: 0.27, blue: 0.32)
        }
    }
    var blackBottom: Color {
        switch self {
        case .classicIvory, .obsidianDark, .concertGrand: return Color.black
        case .neonSynth: return Color(red: 0.04, green: 0.02, blue: 0.10)
        case .walnutWood: return Color(red: 0.09, green: 0.05, blue: 0.02)
        case .pearlMinimal: return Color(red: 0.10, green: 0.12, blue: 0.16)
        }
    }
    var blackBorder: Color {
        switch self {
        case .obsidianDark: return Color(red: 0.96, green: 0.84, blue: 0.50).opacity(0.28)
        case .neonSynth: return Color(red: 0.92, green: 0.28, blue: 0.86).opacity(0.65)
        case .walnutWood: return Color(red: 0.80, green: 0.52, blue: 0.28).opacity(0.42)
        default: return Color.black
        }
    }
    var activeTop: Color {
        switch self {
        case .classicIvory, .obsidianDark, .concertGrand: return Color(red: 0.97, green: 0.86, blue: 0.52)
        case .neonSynth: return Color(red: 0.22, green: 0.90, blue: 1.0)
        case .walnutWood: return Color(red: 0.90, green: 0.62, blue: 0.34)
        case .pearlMinimal: return Color(red: 0.86, green: 0.78, blue: 0.55)
        }
    }
    var activeBottom: Color {
        switch self {
        case .classicIvory, .obsidianDark, .concertGrand: return Color(red: 0.83, green: 0.62, blue: 0.16)
        case .neonSynth: return Color(red: 0.78, green: 0.22, blue: 0.95)
        case .walnutWood: return Color(red: 0.64, green: 0.34, blue: 0.12)
        case .pearlMinimal: return Color(red: 0.68, green: 0.58, blue: 0.34)
        }
    }
    var feltRail: Color {
        switch self {
        case .classicIvory: return Color(red: 0.52, green: 0.12, blue: 0.18)
        case .obsidianDark: return Color(red: 0.83, green: 0.68, blue: 0.22)
        case .concertGrand: return Color(red: 0.45, green: 0.08, blue: 0.12)
        case .neonSynth: return Color.cyan
        case .walnutWood: return Color(red: 0.52, green: 0.28, blue: 0.14)
        case .pearlMinimal: return Color(white: 0.68)
        }
    }
    var labelColor: Color {
        switch self {
        case .obsidianDark: return Color(red: 0.96, green: 0.84, blue: 0.50).opacity(0.75)
        case .neonSynth: return Color.cyan.opacity(0.85)
        default: return Color.black.opacity(0.55)
        }
    }
    var bedBackground: Color {
        switch self {
        case .walnutWood: return Color(red: 0.16, green: 0.09, blue: 0.05)
        case .neonSynth: return Color(red: 0.03, green: 0.03, blue: 0.09)
        case .pearlMinimal: return Color(red: 0.12, green: 0.14, blue: 0.18)
        default: return Color(red: 0.02, green: 0.025, blue: 0.04)
        }
    }
}

struct ContentView: View {
    @ObservedObject var audioEngine: WorshipAudioEngine
    @ObservedObject var midiManager: CoreMIDIManager
    @StateObject private var songbook = SongbookStore()

    @State private var selectedTab: StudioTab = .pads
    @State private var searchText: String = ""
    @State private var selectedCategory: SongCategory = .all
    @State private var selectedPresetGenre: String = "all"
    @State private var quoteIndex: Int = 0
    @State private var lastTapTime: Date? = nil
    @State private var showBLEMIDISheet: Bool = false
    @State private var showLyricsSheet: Bool = false
    @State private var showSettingsSheet: Bool = false
    @State private var showSF2Importer: Bool = false
    @State private var showTemplateImporter: Bool = false
    @State private var statusAlertMessage: String? = nil
    @State private var shareFileURL: URL? = nil
    @State private var showShareSheet: Bool = false
    @State private var pianoJumpTarget: Int? = 60

    @AppStorage("sanctuary88_key_design") private var keyDesignRaw: String = PianoKeyDesign.classicIvory.rawValue
    @AppStorage("sanctuary88_key_scale") private var keyScale: Double = 0.85
    @AppStorage("sanctuary88_view_only") private var viewOnlyMode: Bool = false
    @AppStorage("sanctuary88_theme") private var themeRaw: String = StudioTheme.gold.rawValue
    @AppStorage("sanctuary88_lang") private var langRaw: String = StudioLanguage.en.rawValue
    @AppStorage("sanctuary88_show_keys") private var showKeyLabels: Bool = true
    @AppStorage("sanctuary88_show_scripture") private var showScripture: Bool = true
    @AppStorage("sanctuary88_focus_mode") private var focusMode: Bool = false

    private var theme: StudioTheme { StudioTheme(rawValue: themeRaw) ?? .gold }
    private var lang: StudioLanguage { StudioLanguage(rawValue: langRaw) ?? .en }
    private var keyDesign: PianoKeyDesign { PianoKeyDesign(rawValue: keyDesignRaw) ?? .classicIvory }

    private var bgObsidian: Color { theme.bgObsidian }
    private var bgPanel: Color { theme.bgPanel }
    private var goldBright: Color { theme.accentBright }
    private var goldPrimary: Color { theme.accentPrimary }
    private var ivoryText: Color { theme.primaryText }
    private var stoneText: Color { theme.mutedText }

    var body: some View {
        ZStack {
            bgObsidian.ignoresSafeArea()

            GeometryReader { geo in
                let isLandscape = geo.size.width > geo.size.height
                let isCompactWidth = geo.size.width < 520
                let hPad: CGFloat = isCompactWidth ? 10 : 16
                let baseBedH: CGFloat = isLandscape ? 92 : (geo.size.height > 820 ? 128 : 114)
                let keyBedHeight: CGFloat = max(56, min(175, baseBedH * CGFloat(keyScale)))

                VStack(spacing: isLandscape ? 4 : 6) {
                    topStudioBar
                        .padding(.horizontal, hPad)
                        .padding(.top, isLandscape ? 2 : 4)
                        .background(bgPanel.opacity(0.96).ignoresSafeArea(edges: [.top, .horizontal]))

                    if !focusMode {
                        activeSongRibbon
                            .padding(.horizontal, hPad)

                        compactMixerBar
                            .padding(.horizontal, hPad)

                        tabSwitcherBar
                            .padding(.horizontal, hPad)

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 10) {
                                switch selectedTab {
                                case .pads:
                                    padsPanel(columnsCount: isCompactWidth ? 4 : 6)
                                case .keysFX:
                                    keysAndFXPanel
                                case .beats:
                                    beatsPanel
                                case .songbook:
                                    songbookPanel
                                case .setlist:
                                    setlistPanel
                                }

                                if showScripture {
                                    scriptureCard
                                }
                            }
                            .padding(.horizontal, hPad)
                            .padding(.bottom, 6)
                        }
                    } else {
                        Spacer(minLength: 4)
                        activeSongRibbon
                            .padding(.horizontal, hPad)
                        compactMixerBar
                            .padding(.horizontal, hPad)
                        Spacer(minLength: 4)
                    }

                    piano88Section(height: keyBedHeight)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            }
            .ignoresSafeArea(.container, edges: [.horizontal, .bottom])
        }
        .preferredColorScheme(theme.isLight ? .light : .dark)
        .sheet(isPresented: $showBLEMIDISheet) {
            BluetoothMIDIView().ignoresSafeArea()
        }
        .sheet(isPresented: $showLyricsSheet) {
            LyricsChordsModalView(songbook: songbook, audioEngine: audioEngine, theme: theme)
        }
        .sheet(isPresented: $showSettingsSheet) {
            StudioSettingsSheetView(
                audioEngine: audioEngine,
                midiManager: midiManager,
                themeRaw: $themeRaw,
                langRaw: $langRaw,
                keyDesignRaw: $keyDesignRaw,
                keyScale: $keyScale,
                viewOnlyMode: $viewOnlyMode,
                showKeyLabels: $showKeyLabels,
                showScripture: $showScripture,
                focusMode: $focusMode,
                onOpenBLE: { showSettingsSheet = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { showBLEMIDISheet = true } },
                onImportSF2: { showSettingsSheet = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { showSF2Importer = true } },
                onImportTemplate: { showSettingsSheet = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { showTemplateImporter = true } },
                onAlert: { msg in statusAlertMessage = msg }
            )
        }
        .fileImporter(
            isPresented: $showSF2Importer,
            allowedContentTypes: [UTType(filenameExtension: "sf2") ?? .audio, UTType(filenameExtension: "dls") ?? .audio],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    do { try audioEngine.loadSoundFont(from: url) }
                    catch { statusAlertMessage = "SoundFont error: \(error.localizedDescription)" }
                }
            case .failure(let err): statusAlertMessage = err.localizedDescription
            }
        }
        .fileImporter(
            isPresented: $showTemplateImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    let okAccess = url.startAccessingSecurityScopedResource()
                    defer { if okAccess { url.stopAccessingSecurityScopedResource() } }
                    if let txt = try? String(contentsOf: url, encoding: .utf8), audioEngine.importTemplateJSON(txt) {
                        statusAlertMessage = "Template loaded successfully."
                    } else {
                        statusAlertMessage = "Invalid JSON template format."
                    }
                }
            case .failure(let err): statusAlertMessage = err.localizedDescription
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = shareFileURL {
                ActivityShareSheet(activityItems: [url])
            }
        }
        .alert("Sanctuary Keys 88", isPresented: Binding(get: { statusAlertMessage != nil }, set: { if !$0 { statusAlertMessage = nil } })) {
            Button("OK", role: .cancel) { statusAlertMessage = nil }
        } message: { Text(statusAlertMessage ?? "") }
    }

    private var topStudioBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "pianokeys.inverse")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(goldBright)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 5) {
                        Text("Sanctuary 88")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .foregroundColor(ivoryText)
                        Text("v6.0.7")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(goldBright)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(goldPrimary.opacity(0.22))
                            .overlay(Capsule().stroke(goldBright.opacity(0.6), lineWidth: 0.8))
                            .clipShape(Capsule())
                    }
                    Button {
                        audioEngine.forceRefreshAudioRoute()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: audioEngine.audioRunning ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                .font(.system(size: 8.5))
                            Text(String(format: "%@ · %.1f ms", audioEngine.currentRouteName, audioEngine.hardwareLatencyMs))
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        }
                        .foregroundColor(audioEngine.audioRunning ? .green.opacity(0.92) : .orange)
                    }
                }
            }

            Spacer()

            HStack(spacing: 5) {
                Button {
                    midiManager.rescanSources()
                    showBLEMIDISheet = true
                } label: {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(midiManager.midiActivity ? goldBright : (midiManager.connectedCount > 0 ? Color.green : Color.gray))
                            .frame(width: 7, height: 7)
                        Text(midiManager.connectedCount > 0 ? "MIDI ✓" : "MIDI")
                            .font(.system(size: 10.5, weight: .bold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(bgObsidian.opacity(0.75))
                    .overlay(Capsule().stroke(goldPrimary.opacity(0.35), lineWidth: 1))
                    .clipShape(Capsule())
                    .foregroundColor(ivoryText)
                }

                Button {
                    showSettingsSheet = true
                } label: {
                    Image(systemName: "slider.horizontal.2.square")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(6)
                        .background(bgObsidian.opacity(0.75))
                        .overlay(Circle().stroke(goldPrimary.opacity(0.4), lineWidth: 1))
                        .clipShape(Circle())
                        .foregroundColor(goldBright)
                }

                Button {
                    focusMode.toggle()
                } label: {
                    Image(systemName: focusMode ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 11, weight: .bold))
                        .padding(6)
                        .background(focusMode ? goldPrimary.opacity(0.28) : bgObsidian.opacity(0.75))
                        .overlay(Circle().stroke(goldPrimary.opacity(0.4), lineWidth: 1))
                        .clipShape(Circle())
                        .foregroundColor(goldBright)
                }

                Button {
                    audioEngine.panicAllNotesOff()
                } label: {
                    Text("Panic")
                        .font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Color.red.opacity(0.18))
                        .overlay(Capsule().stroke(Color.red.opacity(0.55), lineWidth: 1))
                        .clipShape(Capsule())
                        .foregroundColor(.red)
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var activeSongRibbon: some View {
        let s = songbook.currentSong
        let effKey = ChordTransposer.transposeKey(s.originalKey, semitones: audioEngine.transposeSemitones)
        let shiftedChords = s.chords.map { ChordTransposer.transposeChord($0, semitones: audioEngine.transposeSemitones) }

        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text("\(effKey) · \(audioEngine.bpm)")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundColor(bgObsidian)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(goldBright)
                    .clipShape(Capsule())

                Text(s.title)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(ivoryText)
                    .lineLimit(1)

                Spacer()

                HStack(spacing: 4) {
                    Button("-1") { applyTransposeDelta(-1) }
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 7).padding(.vertical, 3.5)
                        .background(bgObsidian.opacity(0.75))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(goldPrimary.opacity(0.4), lineWidth: 1))
                        .foregroundColor(ivoryText)

                    Button("+1") { applyTransposeDelta(1) }
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 7).padding(.vertical, 3.5)
                        .background(bgObsidian.opacity(0.75))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(goldPrimary.opacity(0.4), lineWidth: 1))
                        .foregroundColor(ivoryText)

                    Button { showLyricsSheet = true } label: {
                        Text("Chords")
                            .font(.system(size: 10.5, weight: .bold))
                            .padding(.horizontal, 8).padding(.vertical, 3.5)
                            .background(goldPrimary.opacity(0.24))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(goldBright.opacity(0.6), lineWidth: 1))
                            .foregroundColor(goldBright)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(Array(shiftedChords.enumerated()), id: \.offset) { _, ch in
                        Text(ch)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(Color.cyan)
                            .padding(.horizontal, 7).padding(.vertical, 2)
                            .background(Color.cyan.opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.cyan.opacity(0.35), lineWidth: 1))
                    }
                    Text("“\(s.lyricSnippet)”")
                        .font(.system(size: 10.5, design: .serif)).italic()
                        .foregroundColor(stoneText).lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(goldPrimary.opacity(0.32), lineWidth: 1))
        .cornerRadius(12)
    }

    private var compactMixerBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button {
                    audioEngine.toggleMute()
                } label: {
                    Image(systemName: audioEngine.masterMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 11, weight: .bold))
                        .padding(6)
                        .background(audioEngine.masterMuted ? Color.red.opacity(0.25) : goldPrimary.opacity(0.25))
                        .clipShape(Circle())
                        .foregroundColor(audioEngine.masterMuted ? .red : goldBright)
                }

                miniFader(label: "MST", val: Binding(get: { audioEngine.masterVolume }, set: { audioEngine.setMasterVolume($0) }), range: 0...1.2)
                miniFader(label: "KEY", val: Binding(get: { audioEngine.keysVolume }, set: { audioEngine.setKeysVolume($0) }), range: 0...1)
                miniFader(label: "PAD", val: Binding(get: { audioEngine.padVolume }, set: { audioEngine.setPadVolume($0) }), range: 0...1)
                miniFader(label: "BEAT", val: Binding(get: { audioEngine.beatVolume }, set: { audioEngine.setBeatVolume($0) }), range: 0...1)

                Button {
                    audioEngine.toggleDirectDry()
                } label: {
                    Text(audioEngine.directDryMode ? "DRY ON" : "DRY")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .background(audioEngine.directDryMode ? goldBright : bgObsidian.opacity(0.8))
                        .foregroundColor(audioEngine.directDryMode ? bgObsidian : stoneText)
                        .clipShape(Capsule())
                }

                Menu {
                    ForEach([1, 2, 4, 8], id: \.self) { b in
                        Button("\(b) Bar\(b == 1 ? "" : "s")") {
                            audioEngine.setLooperBarsCount(b)
                        }
                    }
                    Divider()
                    Button(audioEngine.looperOverdub ? "Overdub: ON ✓" : "Overdub: OFF") {
                        audioEngine.toggleLooperOverdub()
                    }
                    Button("Clear Loop") {
                        audioEngine.clearLooperSequence()
                    }
                } label: {
                    Text("\(audioEngine.looperBars)B")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 7).padding(.vertical, 5)
                        .background(bgObsidian.opacity(0.85))
                        .overlay(Capsule().stroke(goldPrimary.opacity(0.45), lineWidth: 1))
                        .foregroundColor(goldBright)
                        .clipShape(Capsule())
                }

                Button {
                    audioEngine.toggleLooperRecord()
                } label: {
                    HStack(spacing: 3) {
                        Circle().fill(audioEngine.looperModeText == "Rec" ? Color.red : Color.red.opacity(0.5)).frame(width: 6, height: 6)
                        Text(audioEngine.looperModeText == "Rec" ? "REC \(audioEngine.looperEventCount)" : "LOOP")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    }
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(audioEngine.looperModeText == "Rec" ? Color.red.opacity(0.28) : bgObsidian.opacity(0.8))
                    .foregroundColor(audioEngine.looperModeText == "Rec" ? .red : ivoryText)
                    .clipShape(Capsule())
                }

                if audioEngine.looperEventCount > 0 {
                    Button {
                        audioEngine.toggleLooperPlay()
                    } label: {
                        Image(systemName: audioEngine.looperModeText == "Loop" ? "stop.fill" : "repeat")
                            .font(.system(size: 10, weight: .bold))
                            .padding(6)
                            .background(audioEngine.looperModeText == "Loop" ? goldBright : bgObsidian.opacity(0.8))
                            .foregroundColor(audioEngine.looperModeText == "Loop" ? bgObsidian : goldBright)
                            .clipShape(Circle())
                    }
                }

                Button {
                    if let saved = audioEngine.toggleAudioRecording() {
                        shareFileURL = saved
                        showShareSheet = true
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: audioEngine.isRecordingAudio ? "record.circle.fill" : "square.and.arrow.down")
                            .font(.system(size: 10, weight: .bold))
                        Text(audioEngine.isRecordingAudio ? String(format: "%.0fs", audioEngine.recordedSeconds) : "SAVE")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    }
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(audioEngine.isRecordingAudio ? Color.red : goldPrimary.opacity(0.24))
                    .foregroundColor(audioEngine.isRecordingAudio ? .white : goldBright)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
        }
        .background(bgPanel.opacity(0.92))
        .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(11)
    }

    private func miniFader(label: String, val: Binding<Float>, range: ClosedRange<Float>) -> some View {
        VStack(spacing: 1) {
            HStack(spacing: 4) {
                Text(label).font(.system(size: 8.5, weight: .bold)).foregroundColor(stoneText)
                Text("\(Int(val.wrappedValue * 100))%").font(.system(size: 8.5, design: .monospaced)).foregroundColor(goldBright)
            }
            Slider(value: val, in: range)
                .controlSize(.mini)
                .tint(goldBright)
                .frame(width: 82)
        }
    }

    private var tabSwitcherBar: some View {
        HStack(spacing: 5) {
            ForEach(StudioTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) { selectedTab = tab }
                } label: {
                    VStack(spacing: 2.5) {
                        Image(systemName: tab.icon).font(.system(size: 12.5, weight: .semibold))
                        Text(tab.title(for: lang))
                            .font(.system(size: 9.5, weight: .bold))
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6.5)
                    .background(selectedTab == tab ? goldPrimary.opacity(0.26) : bgPanel.opacity(0.78))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(selectedTab == tab ? goldBright : Color.white.opacity(0.08), lineWidth: 1))
                    .foregroundColor(selectedTab == tab ? goldBright : stoneText)
                    .cornerRadius(10)
                }
            }
        }
    }

    private func padsPanel(columnsCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Sanctuary Worship Pads")
                    .font(.system(size: 14.5, weight: .bold, design: .serif))
                    .foregroundColor(goldBright)
                Spacer()
                Button(audioEngine.isMajorPad ? "Major" : "Minor") { audioEngine.togglePadTonality() }
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 10).padding(.vertical, 4.5)
                    .background(goldPrimary.opacity(0.22))
                    .overlay(Capsule().stroke(goldBright.opacity(0.65), lineWidth: 1))
                    .clipShape(Capsule()).foregroundColor(goldBright)
                Button("Fade") { audioEngine.stopPad() }
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 9).padding(.vertical, 4.5)
                    .background(Color.white.opacity(0.07))
                    .clipShape(Capsule()).foregroundColor(ivoryText)
            }

            HStack(spacing: 8) {
                Menu {
                    ForEach(PadTimbreMode.allCases) { t in
                        Button(t.displayName) { audioEngine.setPadTimbre(t) }
                    }
                } label: {
                    Label("Timbre: \(audioEngine.padTimbre.displayName)", systemImage: "waveform")
                        .font(.system(size: 10.5, weight: .semibold))
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(bgObsidian.opacity(0.8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(goldPrimary.opacity(0.35), lineWidth: 1))
                        .foregroundColor(ivoryText)
                }
                Menu {
                    ForEach(PadProgressionMode.allCases) { pm in
                        Button(pm.displayName) { audioEngine.setPadProgression(pm) }
                    }
                } label: {
                    Label(audioEngine.padProgression.displayName, systemImage: "music.quarternote.3")
                        .font(.system(size: 10.5, weight: .semibold)).lineLimit(1)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(bgObsidian.opacity(0.8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(goldPrimary.opacity(0.35), lineWidth: 1))
                        .foregroundColor(goldBright)
                }
                Spacer()
            }

            let columns = Array(repeating: GridItem(.flexible(), spacing: 7), count: max(4, columnsCount))
            LazyVGrid(columns: columns, spacing: 7) {
                ForEach(0..<12, id: \.self) { idx in
                    let isActive = audioEngine.activePadRoot == idx
                    Button { audioEngine.togglePad(rootIndex: idx) } label: {
                        VStack(spacing: 1) {
                            Text(ChordTransposer.chromaticNotes[idx] + (audioEngine.isMajorPad ? "" : "m"))
                                .font(.system(size: 15, weight: .bold, design: .serif))
                            Text(isActive ? "ACTIVE" : "PAD")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                                .opacity(isActive ? 1.0 : 0.5)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(isActive ? goldPrimary.opacity(0.32) : bgObsidian.opacity(0.82))
                        .overlay(RoundedRectangle(cornerRadius: 11).stroke(isActive ? goldBright : Color.white.opacity(0.1), lineWidth: isActive ? 1.6 : 1))
                        .foregroundColor(isActive ? goldBright : ivoryText).cornerRadius(11)
                    }
                }
            }

            fxSliderRow(title: "Pad Fade", valueText: String(format: "%.1fs", audioEngine.padFadeSec)) {
                Slider(value: Binding(get: { audioEngine.padFadeSec }, set: { audioEngine.setPadFade($0) }), in: 0.2...5.0).tint(goldBright)
            }

            Divider().overlay(Color.white.opacity(0.08))

            Text("Studio Scenes (24)")
                .font(.system(size: 12, weight: .bold)).foregroundColor(stoneText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(["all", "worship", "gospel", "lofi", "hiphop", "edm", "afro", "cinematic", "rock"], id: \.self) { g in
                        Button(g.uppercased()) { selectedPresetGenre = g }
                            .font(.system(size: 9.5, weight: .bold))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(selectedPresetGenre == g ? goldPrimary.opacity(0.28) : bgObsidian.opacity(0.75))
                            .clipShape(Capsule())
                            .foregroundColor(selectedPresetGenre == g ? goldBright : stoneText)
                    }
                }
            }
            let sceneList = selectedPresetGenre == "all" ? SongbookStore.studioPresets : SongbookStore.studioPresets.filter { $0.genre == selectedPresetGenre }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                ForEach(sceneList) { sc in
                    Button { audioEngine.applyScenePreset(sc) } label: {
                        VStack(alignment: .leading, spacing: 1.5) {
                            Text(sc.name).font(.system(size: 11, weight: .bold)).lineLimit(1)
                            Text("\(sc.genre.uppercased()) · \(sc.bpm) BPM").font(.system(size: 9, design: .monospaced)).foregroundColor(goldBright)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 9).padding(.vertical, 7)
                        .background(bgObsidian.opacity(0.78))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.08), lineWidth: 1))
                        .foregroundColor(ivoryText).cornerRadius(9)
                    }
                }
            }
        }
        .padding(13).background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(16)
    }

    private var keysAndFXPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Keys Engine & DSP Rack")
                    .font(.system(size: 14.5, weight: .bold, design: .serif)).foregroundColor(goldBright)
                Spacer()
                Button(audioEngine.sustainDown ? "CC64: ON" : "CC64: OFF") { audioEngine.setSustain(!audioEngine.sustainDown) }
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 9).padding(.vertical, 4.5)
                    .background(audioEngine.sustainDown ? goldPrimary.opacity(0.3) : bgObsidian.opacity(0.8))
                    .overlay(Capsule().stroke(audioEngine.sustainDown ? goldBright : Color.white.opacity(0.12), lineWidth: 1))
                    .clipShape(Capsule()).foregroundColor(audioEngine.sustainDown ? goldBright : ivoryText)
                Button(audioEngine.splitMode ? "Split ON" : "Full 88") { audioEngine.setSplit(enabled: !audioEngine.splitMode, midi: audioEngine.splitMidi) }
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 9).padding(.vertical, 4.5)
                    .background(audioEngine.splitMode ? Color.cyan.opacity(0.24) : bgObsidian.opacity(0.8))
                    .clipShape(Capsule()).foregroundColor(audioEngine.splitMode ? .cyan : ivoryText)
            }

            HStack(spacing: 8) {
                Menu {
                    ForEach(PianoVoiceMode.allCases) { m in
                        Button(m.displayName) {
                            if m == .customSample && audioEngine.loadedSoundFontName == nil { showSF2Importer = true }
                            else { audioEngine.selectVoiceMode(m) }
                        }
                    }
                } label: {
                    Label("A: \(audioEngine.voiceMode.displayName)", systemImage: "pianokeys")
                        .font(.system(size: 11, weight: .bold)).lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(bgObsidian.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(goldPrimary.opacity(0.45), lineWidth: 1))
                        .foregroundColor(goldBright)
                }

                Menu {
                    ForEach(LayerVoiceBMode.allCases) { mb in
                        Button(mb.displayName) { audioEngine.selectVoiceB(mb) }
                    }
                } label: {
                    Label("B: \(audioEngine.voiceBMode.displayName)", systemImage: "square.stack.3d.up")
                        .font(.system(size: 11, weight: .bold)).lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(bgObsidian.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.14), lineWidth: 1))
                        .foregroundColor(ivoryText)
                }
            }

            VStack(spacing: 7) {
                fxSliderRow(title: "Layer B Vol", valueText: "\(Int(audioEngine.layerBVolume * 100))%") {
                    Slider(value: Binding(get: { audioEngine.layerBVolume }, set: { audioEngine.setLayerBVolume($0) }), in: 0...1).tint(goldBright)
                }
                fxSliderRow(title: "Attack", valueText: "\(Int(audioEngine.attackMs)) ms") {
                    Slider(value: Binding(get: { audioEngine.attackMs }, set: { audioEngine.setEnvelope(attackMs: $0, releaseSec: audioEngine.releaseSec) }), in: 2...120).tint(goldBright)
                }
                fxSliderRow(title: "Release", valueText: String(format: "%.2fs", audioEngine.releaseSec)) {
                    Slider(value: Binding(get: { audioEngine.releaseSec }, set: { audioEngine.setEnvelope(attackMs: audioEngine.attackMs, releaseSec: $0) }), in: 0.08...3.0).tint(goldBright)
                }

                Divider().overlay(Color.white.opacity(0.08))

                fxSliderRow(title: "Swell Filter", valueText: "\(Int(audioEngine.swellValue * 100))%") {
                    Slider(value: Binding(get: { audioEngine.swellValue }, set: { audioEngine.setSwell($0) }), in: 0...1).tint(goldBright)
                }
                fxSliderRow(title: "Tube Warmth", valueText: "\(Int(audioEngine.drivePct))%") {
                    Slider(value: Binding(get: { audioEngine.drivePct }, set: { audioEngine.setDrive($0) }), in: 0...100).tint(goldBright)
                }
                fxSliderRow(title: "EQ Low / Mid / Hi", valueText: String(format: "%.0f/%.0f/%.0f", audioEngine.eqLowDb, audioEngine.eqMidDb, audioEngine.eqHighDb)) {
                    HStack(spacing: 4) {
                        Slider(value: Binding(get: { audioEngine.eqLowDb }, set: { audioEngine.setEQ(low: $0, mid: audioEngine.eqMidDb, high: audioEngine.eqHighDb) }), in: -10...10).tint(goldBright)
                        Slider(value: Binding(get: { audioEngine.eqMidDb }, set: { audioEngine.setEQ(low: audioEngine.eqLowDb, mid: $0, high: audioEngine.eqHighDb) }), in: -10...10).tint(goldBright)
                        Slider(value: Binding(get: { audioEngine.eqHighDb }, set: { audioEngine.setEQ(low: audioEngine.eqLowDb, mid: audioEngine.eqMidDb, high: $0) }), in: -10...10).tint(goldBright)
                    }
                }
                fxSliderRow(title: "Chorus", valueText: "\(Int(audioEngine.chorusMix))%") {
                    Slider(value: Binding(get: { audioEngine.chorusMix }, set: { audioEngine.setChorus($0) }), in: 0...100).tint(goldBright)
                }
                fxSliderRow(title: "Tape Delay", valueText: "\(Int(audioEngine.delayMix))%") {
                    Slider(value: Binding(get: { audioEngine.delayMix }, set: { audioEngine.setDelay($0) }), in: 0...85).tint(goldBright)
                }
                HStack(spacing: 6) {
                    Text("Delay Subdiv").font(.system(size: 11, weight: .semibold)).foregroundColor(stoneText)
                    ForEach(DelaySubdivisionMode.allCases) { sd in
                        Button(sd.rawValue) { audioEngine.setDelaySubdivision(sd) }
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 7).padding(.vertical, 3.5)
                            .background(audioEngine.delaySubdivision == sd ? goldBright : bgObsidian.opacity(0.8))
                            .foregroundColor(audioEngine.delaySubdivision == sd ? bgObsidian : ivoryText)
                            .clipShape(Capsule())
                    }
                    Spacer()
                }
                fxSliderRow(title: "Reverb (\(audioEngine.reverbStyle.displayName))", valueText: "\(Int(audioEngine.reverbMix))%") {
                    Slider(value: Binding(get: { audioEngine.reverbMix }, set: { audioEngine.setReverb($0) }), in: 0...100).tint(goldBright)
                }
                HStack(spacing: 6) {
                    ForEach(ReverbStyleMode.allCases) { rs in
                        Button(rs.displayName) { audioEngine.setReverbStyle(rs) }
                            .font(.system(size: 9.5, weight: .bold))
                            .padding(.horizontal, 8).padding(.vertical, 3.5)
                            .background(audioEngine.reverbStyle == rs ? goldPrimary.opacity(0.32) : bgObsidian.opacity(0.8))
                            .foregroundColor(audioEngine.reverbStyle == rs ? goldBright : stoneText)
                            .clipShape(Capsule())
                    }
                }
                fxSliderRow(title: "FX Send Level", valueText: "\(Int(audioEngine.fxSendVolume * 100))%") {
                    Slider(value: Binding(get: { audioEngine.fxSendVolume }, set: { audioEngine.setFXSendVolume($0) }), in: 0...1).tint(goldBright)
                }
            }
        }
        .padding(13).background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(16)
    }

    private var beatsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("16-Step Beat Engine")
                    .font(.system(size: 14.5, weight: .bold, design: .serif)).foregroundColor(goldBright)
                Spacer()
                Button(audioEngine.beatPlaying ? "⏹ Stop" : "▶ Play") { audioEngine.toggleBeatPlayback() }
                    .font(.system(size: 11.5, weight: .bold))
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background(goldBright).foregroundColor(bgObsidian).clipShape(Capsule())
                Button("Clear") { audioEngine.clearBeatGrid() }
                    .font(.system(size: 10.5, weight: .semibold))
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(Color.white.opacity(0.07)).foregroundColor(ivoryText).clipShape(Capsule())
            }

            HStack(spacing: 8) {
                Menu {
                    ForEach(SongbookStore.beatPatterns) { bp in
                        Button(bp.name) { audioEngine.loadBeatPattern(bp, overwriteBpm: true) }
                    }
                } label: {
                    let curName = SongbookStore.beatPatterns.first(where: { $0.id == audioEngine.selectedBeatId })?.name ?? "Select Pattern"
                    Label(curName, systemImage: "music.note")
                        .font(.system(size: 10.5, weight: .semibold)).lineLimit(1)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(bgObsidian.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(goldPrimary.opacity(0.4), lineWidth: 1))
                        .foregroundColor(goldBright)
                }

                Menu {
                    ForEach(DrumKitMode.allCases) { k in
                        Button(k.displayName) { audioEngine.setDrumKit(k) }
                    }
                } label: {
                    Text("Kit: \(audioEngine.drumKit.displayName)")
                        .font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(bgObsidian.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.14), lineWidth: 1))
                        .foregroundColor(ivoryText)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                Text("\(audioEngine.bpm) BPM").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(goldBright)
                Stepper("", value: Binding(get: { audioEngine.bpm }, set: { audioEngine.syncDelayToBPM($0) }), in: 45...180).labelsHidden()
                Button("Tap") { handleTapTempo() }
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(goldPrimary.opacity(0.24)).foregroundColor(goldBright).clipShape(Capsule())
                Spacer()
                Text("Swing \(Int(audioEngine.swingPct))%").font(.system(size: 10, design: .monospaced)).foregroundColor(stoneText)
            }
            Slider(value: Binding(get: { audioEngine.swingPct }, set: { audioEngine.swingPct = $0 }), in: 0...45).tint(goldBright)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 5) {
                    drumRow(track: 0, label: "KICK", steps: audioEngine.kickSteps)
                    drumRow(track: 1, label: "SNARE", steps: audioEngine.snareSteps)
                    drumRow(track: 2, label: "HI-HAT", steps: audioEngine.hatSteps)
                    drumRow(track: 3, label: "PERC", steps: audioEngine.percSteps)
                }
            }
        }
        .padding(13).background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(16)
    }

    private func drumRow(track: Int, label: String, steps: [Int]) -> some View {
        HStack(spacing: 4) {
            Button(label) { audioEngine.triggerDrumPreview(track) }
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .frame(width: 50, alignment: .leading)
                .foregroundColor(goldBright)
            ForEach(0..<16, id: \.self) { s in
                let isOn = steps.indices.contains(s) && steps[s] == 1
                let isNow = audioEngine.currentBeatStep == s
                Button { audioEngine.toggleBeatStep(track: track, step: s) } label: {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isOn ? (isNow ? Color.cyan : goldBright) : (isNow ? Color.white.opacity(0.25) : bgObsidian.opacity(0.85)))
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(s % 4 == 0 ? goldPrimary.opacity(0.45) : Color.white.opacity(0.08), lineWidth: 1))
                        .frame(width: 24, height: 24)
                }
            }
        }
    }

    private var filteredSongs: [WorshipSong] {
        SongbookStore.catalog.filter { s in
            let catOk = selectedCategory == .all || s.category == selectedCategory
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let qOk = q.isEmpty || s.title.lowercased().contains(q) || s.artist.lowercased().contains(q) || s.originalKey.lowercased() == q
            return catOk && qOk
        }
    }

    private var songbookPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                TextField("Search \(SongbookStore.catalog.count) songs, artist, or key...", text: $searchText)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 10).padding(.vertical, 8)
                    .background(bgObsidian.opacity(0.85))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.12), lineWidth: 1))
                    .cornerRadius(10).foregroundColor(ivoryText).font(.system(size: 13))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(SongCategory.allCases) { cat in
                        Button(cat.rawValue) { selectedCategory = cat }
                            .font(.system(size: 10.5, weight: .bold))
                            .padding(.horizontal, 9).padding(.vertical, 4.5)
                            .background(selectedCategory == cat ? goldPrimary.opacity(0.28) : bgObsidian.opacity(0.8))
                            .overlay(Capsule().stroke(selectedCategory == cat ? goldBright : Color.white.opacity(0.1), lineWidth: 1))
                            .clipShape(Capsule())
                            .foregroundColor(selectedCategory == cat ? goldBright : stoneText)
                    }
                }
            }

            Text("Showing \(filteredSongs.count) of \(SongbookStore.catalog.count) offline songs")
                .font(.system(size: 10, design: .monospaced)).foregroundColor(stoneText)

            LazyVStack(spacing: 7) {
                ForEach(filteredSongs) { song in
                    HStack(spacing: 9) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(song.title).font(.system(size: 12.5, weight: .bold)).foregroundColor(ivoryText)
                            Text("\(song.artist) · Key \(song.originalKey) · \(song.bpm) BPM")
                                .font(.system(size: 10.5, design: .monospaced)).foregroundColor(stoneText)
                            Text(song.chords.joined(separator: " · "))
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(goldBright)
                        }
                        Spacer()
                        Button("Play") { loadSong(song, targetKey: song.originalKey) }
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(goldBright).foregroundColor(bgObsidian).cornerRadius(8)
                        Button("+ Set") { songbook.addToSetlist(song) }
                            .font(.system(size: 10.5, weight: .bold))
                            .padding(.horizontal, 8).padding(.vertical, 6)
                            .background(bgObsidian.opacity(0.85))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(goldPrimary.opacity(0.5), lineWidth: 1))
                            .foregroundColor(goldBright)
                    }
                    .padding(9)
                    .background(bgObsidian.opacity(0.68))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.08), lineWidth: 1))
                    .cornerRadius(11)
                }
            }
        }
        .padding(13).background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(16)
    }

    private var setlistPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("Live Setlist (\(songbook.setlist.count))")
                    .font(.system(size: 14.5, weight: .bold, design: .serif)).foregroundColor(goldBright)
                Spacer()
                Button("Prev") { stepSetlist(-1) }
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(bgObsidian.opacity(0.85)).foregroundColor(ivoryText).cornerRadius(7)
                Button("Next") { stepSetlist(1) }
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(goldBright).foregroundColor(bgObsidian).cornerRadius(7)
                Button("Clear") { songbook.clearSetlist() }
                    .font(.system(size: 10.5, weight: .semibold))
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(Color.red.opacity(0.18)).foregroundColor(.red).cornerRadius(7)
            }

            HStack {
                Toggle("Sync All to Master Key", isOn: $songbook.syncAllKeys)
                    .font(.system(size: 11.5, weight: .semibold)).foregroundColor(ivoryText).tint(goldPrimary)
                if songbook.syncAllKeys {
                    Picker("Key", selection: $songbook.masterKeyIndex) {
                        ForEach(0..<12, id: \.self) { i in Text(ChordTransposer.chromaticNotes[i]).tag(i) }
                    }.pickerStyle(.menu).tint(goldBright)
                }
            }

            LazyVStack(spacing: 7) {
                ForEach(Array(songbook.setlist.enumerated()), id: \.element.id) { idx, item in
                    let song = songbook.song(forId: item.songId)
                    let displayKey = songbook.syncAllKeys ? ChordTransposer.chromaticNotes[songbook.masterKeyIndex] : item.customKey
                    let isCurrent = idx == songbook.activeSetlistIndex

                    HStack(spacing: 7) {
                        Button {
                            songbook.activeSetlistIndex = idx
                            loadSong(song, targetKey: displayKey)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(idx + 1). \(song.title)").font(.system(size: 12.5, weight: .bold)).foregroundColor(isCurrent ? goldBright : ivoryText)
                                Text("Key \(displayKey) · \(song.bpm) BPM · \(song.artist)").font(.system(size: 10, design: .monospaced)).foregroundColor(stoneText)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if !songbook.syncAllKeys {
                            Button(displayKey) {
                                let cur = ChordTransposer.padIndex(forKey: item.customKey).index
                                let next = ChordTransposer.chromaticNotes[(cur + 1) % 12]
                                songbook.setlist[idx].customKey = next
                                songbook.save()
                                if isCurrent { loadSong(song, targetKey: next) }
                            }
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 7).padding(.vertical, 5)
                            .background(goldPrimary.opacity(0.22)).foregroundColor(goldBright).cornerRadius(6)
                        }

                        Button { songbook.moveSetlistItem(from: idx, offset: -1) } label: {
                            Image(systemName: "chevron.up").font(.system(size: 10.5, weight: .bold)).padding(5).background(bgObsidian).foregroundColor(ivoryText).cornerRadius(5)
                        }.disabled(idx == 0)

                        Button { songbook.moveSetlistItem(from: idx, offset: 1) } label: {
                            Image(systemName: "chevron.down").font(.system(size: 10.5, weight: .bold)).padding(5).background(bgObsidian).foregroundColor(ivoryText).cornerRadius(5)
                        }.disabled(idx == songbook.setlist.count - 1)

                        Button { songbook.removeSetlistItem(at: idx) } label: {
                            Image(systemName: "xmark").font(.system(size: 10.5, weight: .bold)).padding(5).background(Color.red.opacity(0.18)).foregroundColor(.red).cornerRadius(5)
                        }
                    }
                    .padding(9)
                    .background(isCurrent ? goldPrimary.opacity(0.16) : bgObsidian.opacity(0.75))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(isCurrent ? goldBright : Color.white.opacity(0.08), lineWidth: 1))
                    .cornerRadius(11)
                }
            }
        }
        .padding(13).background(bgPanel)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .cornerRadius(16)
    }

    private var scriptureCard: some View {
        let q = SongbookStore.quotes[quoteIndex % max(1, SongbookStore.quotes.count)]
        return VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("✦ \(q.type == "pastor" ? "Worship Leaders" : "Worship Scripture")")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced)).foregroundColor(goldBright)
                Spacer()
                Button("Next ↻") { quoteIndex = (quoteIndex + 1) % max(1, SongbookStore.quotes.count) }
                    .font(.system(size: 9.5, weight: .bold)).foregroundColor(ivoryText)
                Button("Copy") { UIPasteboard.general.string = "“\(q.text)” — \(q.ref)" }
                    .font(.system(size: 9.5, weight: .bold)).foregroundColor(goldBright)
            }
            Text("“\(q.text)”").font(.system(size: 11, design: .serif)).italic().foregroundColor(ivoryText)
            Text("— \(q.ref)").font(.system(size: 9.5, design: .monospaced)).foregroundColor(stoneText)
        }
        .padding(10)
        .background(bgPanel.opacity(0.88))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(goldPrimary.opacity(0.24), lineWidth: 1))
        .cornerRadius(12)
    }

    private func piano88Section(height keyHeight: CGFloat) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Text("88-Key Bed")
                    .font(.system(size: 11, weight: .bold, design: .serif)).foregroundColor(goldBright)
                if viewOnlyMode {
                    Text("VIEW").font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(bgObsidian).padding(.horizontal, 5).padding(.vertical, 2).background(Color.cyan).clipShape(Capsule())
                } else if audioEngine.systemVolume < 0.05 {
                    Text("Vol 0%").font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(.black).padding(.horizontal, 6).padding(.vertical, 2).background(Color.orange).clipShape(Capsule())
                }
                Button {
                    keyScale = max(0.55, (keyScale - 0.10).rounded(toPlaces: 2))
                } label: {
                    Image(systemName: "minus.magnifyingglass").font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 6).padding(.vertical, 4)
                        .background(bgObsidian.opacity(0.85)).foregroundColor(ivoryText).cornerRadius(6)
                }
                Button {
                    keyScale = min(1.30, (keyScale + 0.10).rounded(toPlaces: 2))
                } label: {
                    Image(systemName: "plus.magnifyingglass").font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 6).padding(.vertical, 4)
                        .background(bgObsidian.opacity(0.85)).foregroundColor(ivoryText).cornerRadius(6)
                }
                Button {
                    viewOnlyMode.toggle()
                } label: {
                    Image(systemName: viewOnlyMode ? "eye.slash.fill" : "eye")
                        .font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 6).padding(.vertical, 4)
                        .background(viewOnlyMode ? Color.cyan.opacity(0.25) : bgObsidian.opacity(0.85))
                        .foregroundColor(viewOnlyMode ? .cyan : ivoryText).cornerRadius(6)
                }
                Menu {
                    ForEach(PianoKeyDesign.allCases) { design in
                        Button { keyDesignRaw = design.rawValue } label: {
                            Label(design.rawValue, systemImage: keyDesign == design ? "checkmark" : "paintbrush")
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "paintbrush.fill").font(.system(size: 9))
                        Text(keyDesign.shortLabel).font(.system(size: 10, weight: .bold))
                    }
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(goldPrimary.opacity(0.22))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(goldBright.opacity(0.5), lineWidth: 1))
                    .foregroundColor(goldBright).cornerRadius(6)
                }
                Spacer()
                Button("A0") { pianoJumpTarget = 24 }
                    .font(.system(size: 10, weight: .semibold)).padding(.horizontal, 7).padding(.vertical, 4)
                    .background(bgObsidian.opacity(0.85)).foregroundColor(ivoryText).cornerRadius(6)
                Button("C4") { pianoJumpTarget = 60 }
                    .font(.system(size: 10, weight: .bold)).padding(.horizontal, 7).padding(.vertical, 4)
                    .background(goldPrimary.opacity(0.25)).foregroundColor(goldBright).cornerRadius(6)
                Button("C8") { pianoJumpTarget = 96 }
                    .font(.system(size: 10, weight: .semibold)).padding(.horizontal, 7).padding(.vertical, 4)
                    .background(bgObsidian.opacity(0.85)).foregroundColor(ivoryText).cornerRadius(6)
            }
            .padding(.horizontal, 10)

            Piano88KeyboardView(
                activeNotes: audioEngine.activeNotes,
                showLabels: showKeyLabels,
                keyHeight: keyHeight,
                keyScale: CGFloat(keyScale),
                viewOnly: viewOnlyMode,
                design: keyDesign,
                jumpTarget: $pianoJumpTarget,
                onNoteOn: { midi in
                    if !viewOnlyMode { audioEngine.noteOn(midiNote: midi, velocity: 108) }
                },
                onNoteOff: { midi in
                    if !viewOnlyMode { audioEngine.noteOff(midiNote: midi) }
                }
            )
            .frame(height: keyHeight)
        }
        .padding(.top, 5)
        .padding(.bottom, 3)
        .background(bgPanel.opacity(0.96).ignoresSafeArea(edges: [.bottom, .horizontal]))
        .overlay(Rectangle().frame(height: 1).foregroundColor(goldPrimary.opacity(0.35)), alignment: .top)
    }

    private func fxSliderRow<Content: View>(title: String, valueText: String, @ViewBuilder slider: () -> Content) -> some View {
        HStack(spacing: 8) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundColor(stoneText).frame(width: 116, alignment: .leading).lineLimit(1)
            slider()
            Text(valueText).font(.system(size: 10, design: .monospaced)).foregroundColor(goldBright).frame(width: 48, alignment: .trailing).lineLimit(1)
        }
    }

    private func handleTapTempo() {
        let now = Date()
        if let prev = lastTapTime {
            let diff = now.timeIntervalSince(prev)
            if diff > 0.25 && diff < 2.0 {
                audioEngine.syncDelayToBPM(Int(round(60.0 / diff)))
            }
        }
        lastTapTime = now
    }

    private func loadSong(_ song: WorshipSong, targetKey: String) {
        songbook.currentSong = song
        if let va = PianoVoiceMode(rawValue: song.voiceA) { audioEngine.selectVoiceMode(va) }
        if let vb = LayerVoiceBMode(rawValue: song.voiceB) { audioEngine.selectVoiceB(vb) }
        if let pm = PadProgressionMode(rawValue: song.padMode) { audioEngine.setPadProgression(pm) }
        if let pt = PadTimbreMode(rawValue: song.padTimbre) { audioEngine.setPadTimbre(pt) }
        let delta = ChordTransposer.semitoneDelta(from: song.originalKey, to: targetKey)
        audioEngine.setTranspose(delta)
        audioEngine.syncDelayToBPM(song.bpm)
        let pad = ChordTransposer.padIndex(forKey: targetKey)
        audioEngine.setPadDirect(rootIndex: pad.index, major: pad.isMajor)
    }

    private func applyTransposeDelta(_ step: Int) {
        let next = max(-6, min(6, audioEngine.transposeSemitones + step))
        audioEngine.setTranspose(next)
        let effKey = ChordTransposer.transposeKey(songbook.currentSong.originalKey, semitones: next)
        let pad = ChordTransposer.padIndex(forKey: effKey)
        audioEngine.setPadDirect(rootIndex: pad.index, major: pad.isMajor)
    }

    private func stepSetlist(_ delta: Int) {
        guard !songbook.setlist.isEmpty else { return }
        let count = songbook.setlist.count
        songbook.activeSetlistIndex = (songbook.activeSetlistIndex + delta + count) % count
        let item = songbook.setlist[songbook.activeSetlistIndex]
        let song = songbook.song(forId: item.songId)
        let targetKey = songbook.syncAllKeys ? ChordTransposer.chromaticNotes[songbook.masterKeyIndex] : item.customKey
        loadSong(song, targetKey: targetKey)
    }
}

private struct PianoKeySpec: Identifiable {
    let midi: UInt8
    let isBlack: Bool
    let whiteSlot: Int
    let label: String
    var id: UInt8 { midi }
}

private struct Piano88KeyboardView: View {
    let activeNotes: Set<UInt8>
    let showLabels: Bool
    let keyHeight: CGFloat
    let keyScale: CGFloat
    let viewOnly: Bool
    let design: PianoKeyDesign
    @Binding var jumpTarget: Int?
    let onNoteOn: (UInt8) -> Void
    let onNoteOff: (UInt8) -> Void

    @State private var touchedMidi: UInt8? = nil
    private var whiteKeyWidth: CGFloat { max(16, min(52, 34 * keyScale)) }
    private var whiteKeyHeight: CGFloat { max(52, keyHeight - 4) }
    private var blackKeyWidth: CGFloat { max(10, whiteKeyWidth * 0.64) }
    private var blackKeyHeight: CGFloat { whiteKeyHeight * 0.62 }

    private static let allKeys: [PianoKeySpec] = {
        let names = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]
        let blackSet: Set<Int> = [1, 3, 6, 8, 10]
        var result: [PianoKeySpec] = []
        var whiteIndex = 0
        for midi in 21...108 {
            let pc = midi % 12
            let oct = (midi / 12) - 1
            if blackSet.contains(pc) {
                result.append(PianoKeySpec(midi: UInt8(midi), isBlack: true, whiteSlot: whiteIndex, label: "\(names[pc])\(oct)"))
            } else {
                result.append(PianoKeySpec(midi: UInt8(midi), isBlack: false, whiteSlot: whiteIndex, label: "\(names[pc])\(oct)"))
                whiteIndex += 1
            }
        }
        return result
    }()

    private var whiteKeys: [PianoKeySpec] { Self.allKeys.filter { !$0.isBlack } }
    private var blackKeys: [PianoKeySpec] { Self.allKeys.filter { $0.isBlack } }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        ForEach(whiteKeys) { k in
                            let pressed = activeNotes.contains(k.midi) || (viewOnly && touchedMidi == k.midi)
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(pressed ? LinearGradient(colors: [design.activeTop, design.activeBottom], startPoint: .top, endPoint: .bottom)
                                                  : LinearGradient(colors: [design.whiteTop, design.whiteBottom], startPoint: .top, endPoint: .bottom))
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(design.whiteBorder, lineWidth: 0.9))
                                if showLabels && (k.midi % 12 == 0 || k.midi == 21) {
                                    Text(k.label)
                                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                                        .foregroundColor(pressed ? .black : (k.midi == 60 ? design.feltRail : design.labelColor))
                                        .padding(.bottom, 5)
                                }
                            }
                            .frame(width: whiteKeyWidth, height: whiteKeyHeight)
                            .id(Int(k.midi))
                        }
                    }

                    ForEach(blackKeys) { k in
                        let pressed = activeNotes.contains(k.midi) || (viewOnly && touchedMidi == k.midi)
                        let xOffset = CGFloat(k.whiteSlot) * whiteKeyWidth - (blackKeyWidth / 2.0)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(pressed ? LinearGradient(colors: [design.activeTop, design.activeBottom], startPoint: .top, endPoint: .bottom)
                                          : LinearGradient(colors: [design.blackTop, design.blackBottom], startPoint: .top, endPoint: .bottom))
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(design.blackBorder, lineWidth: 1))
                            .frame(width: blackKeyWidth, height: blackKeyHeight)
                            .offset(x: xOffset, y: 3)
                    }
                }
                .padding(.top, 3)
                .overlay(Rectangle().fill(design.feltRail).frame(height: 3), alignment: .top)
                .background(design.bedBackground)
                .frame(width: CGFloat(whiteKeys.count) * whiteKeyWidth, height: whiteKeyHeight + 3)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if let hit = hitTestKey(at: value.location), touchedMidi != hit {
                                if let prev = touchedMidi { onNoteOff(prev) }
                                touchedMidi = hit
                                onNoteOn(hit)
                            }
                        }
                        .onEnded { _ in
                            if let prev = touchedMidi { onNoteOff(prev); touchedMidi = nil }
                        }
                )
            }
            .onAppear { proxy.scrollTo(60, anchor: .center) }
            .onChange(of: jumpTarget) { target in
                if let t = target {
                    withAnimation(.easeInOut(duration: 0.28)) { proxy.scrollTo(t, anchor: .center) }
                    jumpTarget = nil
                }
            }
        }
    }

    private func hitTestKey(at pt: CGPoint) -> UInt8? {
        if pt.y <= blackKeyHeight {
            for k in blackKeys {
                let minX = CGFloat(k.whiteSlot) * whiteKeyWidth - (blackKeyWidth / 2.0)
                if pt.x >= minX && pt.x <= minX + blackKeyWidth { return k.midi }
            }
        }
        let slot = Int(floor(pt.x / whiteKeyWidth))
        if slot >= 0 && slot < whiteKeys.count { return whiteKeys[slot].midi }
        return nil
    }
}

private struct StudioSettingsSheetView: View {
    @ObservedObject var audioEngine: WorshipAudioEngine
    @ObservedObject var midiManager: CoreMIDIManager
    @Binding var themeRaw: String
    @Binding var langRaw: String
    @Binding var keyDesignRaw: String
    @Binding var keyScale: Double
    @Binding var viewOnlyMode: Bool
    @Binding var showKeyLabels: Bool
    @Binding var showScripture: Bool
    @Binding var focusMode: Bool
    let onOpenBLE: () -> Void
    let onImportSF2: () -> Void
    let onImportTemplate: () -> Void
    let onAlert: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Audio Output & Speaker Test") {
                    HStack {
                        Text("Route").foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%@ · %.1f ms", audioEngine.currentRouteName, audioEngine.hardwareLatencyMs))
                            .font(.system(.caption, design: .monospaced))
                    }
                    HStack {
                        Button("Test Sound (C Maj)") { audioEngine.playTestChord() }
                        Spacer()
                        Button("Refresh Speaker") { audioEngine.forceRefreshAudioRoute() }
                    }
                    Toggle("Direct Dry Keys Bypass", isOn: Binding(get: { audioEngine.directDryMode }, set: { _ in audioEngine.toggleDirectDry() }))
                }

                Section("MIDI Controller Hub") {
                    HStack {
                        Text("Connected").foregroundColor(.secondary)
                        Spacer()
                        Text(midiManager.connectedDeviceName).lineLimit(1)
                    }
                    Text(midiManager.lastEventText).font(.system(.caption, design: .monospaced)).foregroundColor(.secondary)
                    Picker("Receive Channel", selection: Binding(get: { midiManager.selectedChannel }, set: { midiManager.setChannelFilter($0) })) {
                        Text("Omni (All 1–16)").tag(-1)
                        ForEach(0..<16, id: \.self) { ch in Text("Channel \(ch + 1)").tag(ch) }
                    }
                    Toggle("Follow Song Transpose", isOn: Binding(get: { audioEngine.followTransposeOnMIDI }, set: { audioEngine.setFollowTranspose($0) }))
                    Toggle("Mute Internal Piano (DAW Pass)", isOn: Binding(get: { audioEngine.muteInternalKeys }, set: { audioEngine.setMuteInternalKeys($0) }))
                    Button("Pair Bluetooth LE MIDI") { onOpenBLE() }
                }

                Section("Appearance & Language") {
                    Picker("Color Theme", selection: $themeRaw) {
                        ForEach(StudioTheme.allCases) { t in Text(t.displayName).tag(t.rawValue) }
                    }
                    Picker("Language", selection: $langRaw) {
                        ForEach(StudioLanguage.allCases) { l in Text(l.label).tag(l.rawValue) }
                    }
                    Picker("Piano Key Design", selection: $keyDesignRaw) {
                        ForEach(PianoKeyDesign.allCases) { d in Text(d.rawValue).tag(d.rawValue) }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Key Size (Smaller / Larger)")
                            Spacer()
                            Text("\(Int(round(keyScale * 100)))%").font(.system(.caption, design: .monospaced)).foregroundColor(.secondary)
                        }
                        Slider(value: $keyScale, in: 0.55...1.30, step: 0.05)
                    }
                    Toggle("View-Only Mode (No Sound on Tap)", isOn: $viewOnlyMode)
                    Toggle("Show Note Names on 88 Keys", isOn: $showKeyLabels)
                    Toggle("Show Worship Scripture Banner", isOn: $showScripture)
                    Toggle("Focus Mode (Keys Only)", isOn: $focusMode)
                }

                Section("SoundFont & Templates (.json)") {
                    Button("Load Custom .sf2 / .dls SoundFont") { onImportSF2() }
                    Button("Copy Current Template (.json)") {
                        UIPasteboard.general.string = audioEngine.exportTemplateJSON()
                        onAlert("Template JSON copied to clipboard.")
                    }
                    Button("Import Template (.json)") { onImportTemplate() }
                }
            }
            .navigationTitle("Studio Hub v6.0.7")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct LyricsChordsModalView: View {
    @ObservedObject var songbook: SongbookStore
    @ObservedObject var audioEngine: WorshipAudioEngine
    let theme: StudioTheme

    @Environment(\.dismiss) private var dismiss
    @State private var fontSize: CGFloat = 16
    @State private var isEditing: Bool = false
    @State private var draftLyrics: String = ""

    var body: some View {
        let s = songbook.currentSong
        let effKey = ChordTransposer.transposeKey(s.originalKey, semitones: audioEngine.transposeSemitones)
        let sheetText = songbook.formattedSheet(for: s, semitones: audioEngine.transposeSemitones)

        NavigationStack {
            ZStack {
                theme.bgObsidian.ignoresSafeArea()
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Button("Tr -1") { audioEngine.setTranspose(audioEngine.transposeSemitones - 1) }.buttonStyle(.bordered).tint(theme.accentBright)
                        Button("Tr +1") { audioEngine.setTranspose(audioEngine.transposeSemitones + 1) }.buttonStyle(.bordered).tint(theme.accentBright)
                        Button("Reset") { audioEngine.setTranspose(0) }.buttonStyle(.bordered)
                        Spacer()
                        Button("A-") { fontSize = max(12, fontSize - 2) }.buttonStyle(.bordered)
                        Button("A+") { fontSize = min(28, fontSize + 2) }.buttonStyle(.bordered)
                    }.padding(.horizontal)

                    if isEditing {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Paste full lyrics with [G] or standalone chord lines:")
                                .font(.caption).foregroundColor(theme.mutedText)
                            TextEditor(text: $draftLyrics)
                                .font(.system(size: 14, design: .monospaced))
                                .scrollContentBackground(.hidden)
                                .padding(8).background(theme.bgPanel).cornerRadius(12)
                            HStack {
                                Button("Cancel") { isEditing = false }.buttonStyle(.bordered)
                                Spacer()
                                Button("Save Lyrics") {
                                    songbook.saveCustomLyrics(songId: s.id, text: draftLyrics)
                                    isEditing = false
                                }.buttonStyle(.borderedProminent).tint(theme.accentBright).foregroundColor(theme.bgObsidian)
                            }
                        }.padding(.horizontal)
                    } else {
                        ScrollView {
                            Text(sheetText)
                                .font(.system(size: fontSize, weight: .medium, design: .monospaced))
                                .foregroundColor(theme.primaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14).background(theme.bgPanel).cornerRadius(14).padding(.horizontal)
                        }
                    }
                }.padding(.top, 10)
            }
            .navigationTitle("\(s.title) (\(effKey))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(isEditing ? "Preview" : "Edit Lyrics") {
                        if !isEditing { draftLyrics = songbook.customLyrics[s.id] ?? sheetText }
                        isEditing.toggle()
                    }.foregroundColor(theme.accentBright)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(theme.accentBright)
                }
            }
        }
        .preferredColorScheme(theme.isLight ? .light : .dark)
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

private struct ActivityShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
