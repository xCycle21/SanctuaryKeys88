import Foundation
import Combine
import SwiftUI

// MARK: - Synthesia Falling-Note Models (Open-Source Compatible .mid + Worship Chord Tracks)

struct SynthesiaNoteEvent: Identifiable, Sendable {
    let id: Int
    let midi: UInt8
    let startSec: Double
    let durationSec: Double
    let isLeftHand: Bool
    let label: String
    let chordName: String
}

enum PracticeAdvanceMode: String, CaseIterable, Identifiable, Sendable {
    case autoAdvance = "Auto"
    case manual = "Manual"
    var id: String { rawValue }
}

enum PracticeHandFilter: String, CaseIterable, Identifiable, Sendable {
    case both = "Both"
    case rightHand = "Right"
    case leftHand = "Left"
    var id: String { rawValue }
}

enum OnlineSearchSource: String, CaseIterable, Identifiable, Sendable {
    case githubMidi = "GitHub MIDI"
    case archiveMidi = "Archive.org"
    case worshipSongs = "Worship Songs"
    var id: String { rawValue }
}

struct OnlineWorshipSearchResult: Identifiable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let source: OnlineSearchSource
    let midiDownloadURL: URL?
    let webURL: URL?
    let suggestedKey: String
    let suggestedBpm: Int
}

// MARK: - Pure Swift Standard MIDI File (.mid) Parser (SMF Format 0 & 1)

enum StandardMIDIFileParser {
    private static let noteNames = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    static func noteLabel(_ midi: UInt8) -> String {
        let pc = Int(midi) % 12
        let oct = (Int(midi) / 12) - 1
        return "\(noteNames[pc])\(oct)"
    }

    static func parse(_ data: Data) -> [SynthesiaNoteEvent] {
        let bytes = [UInt8](data)
        guard bytes.count >= 14 else { return [] }
        guard bytes[0] == 0x4D, bytes[1] == 0x54, bytes[2] == 0x68, bytes[3] == 0x64 else { return [] }

        let headerLen = readUInt32(bytes, at: 4)
        guard headerLen >= 6, bytes.count >= Int(8 + headerLen) else { return [] }
        let trackCount = Int(readUInt16(bytes, at: 10))
        let rawDivision = readUInt16(bytes, at: 12)
        guard (rawDivision & 0x8000) == 0 else { return [] }
        let ppq = max(24.0, Double(rawDivision))

        struct RawNote {
            let midi: UInt8
            let startTick: Int
            let endTick: Int
            let trackIdx: Int
        }
        struct TempoEvent {
            let tick: Int
            let usPerQuarter: Double
        }

        var rawNotes: [RawNote] = []
        var tempos: [TempoEvent] = [TempoEvent(tick: 0, usPerQuarter: 500_000.0)]
        var offset = Int(8 + headerLen)

        for tIdx in 0..<max(1, min(trackCount, 64)) {
            guard offset + 8 <= bytes.count else { break }
            guard bytes[offset] == 0x4D, bytes[offset + 1] == 0x54, bytes[offset + 2] == 0x72, bytes[offset + 3] == 0x6B else { break }
            let trkLen = Int(readUInt32(bytes, at: offset + 4))
            offset += 8
            let trkEnd = min(bytes.count, offset + trkLen)

            var pos = offset
            var absTick = 0
            var runningStatus: UInt8 = 0
            var openNotes: [UInt8: [Int]] = [:]

            while pos < trkEnd {
                let (delta, nextPos) = readVLQ(bytes, from: pos, limit: trkEnd)
                absTick += delta
                pos = nextPos
                guard pos < trkEnd else { break }

                var status = bytes[pos]
                if status >= 0x80 {
                    pos += 1
                    if status < 0xF0 { runningStatus = status }
                } else {
                    status = runningStatus
                }

                if status == 0xFF {
                    guard pos < trkEnd else { break }
                    let metaType = bytes[pos]
                    pos += 1
                    let (mLen, mPos) = readVLQ(bytes, from: pos, limit: trkEnd)
                    pos = mPos
                    if metaType == 0x51 && mLen == 3 && pos + 3 <= trkEnd {
                        let us = (Int(bytes[pos]) << 16) | (Int(bytes[pos + 1]) << 8) | Int(bytes[pos + 2])
                        if us > 10_000 { tempos.append(TempoEvent(tick: absTick, usPerQuarter: Double(us))) }
                    }
                    pos = min(trkEnd, pos + mLen)
                } else if status == 0xF0 || status == 0xF7 {
                    let (sLen, sPos) = readVLQ(bytes, from: pos, limit: trkEnd)
                    pos = min(trkEnd, sPos + sLen)
                } else {
                    let cmd = status & 0xF0
                    let dataCount = (cmd == 0xC0 || cmd == 0xD0) ? 1 : 2
                    guard pos + dataCount <= trkEnd else { break }
                    let d1 = bytes[pos] & 0x7F
                    let d2 = dataCount == 2 ? (bytes[pos + 1] & 0x7F) : 0
                    pos += dataCount

                    if cmd == 0x90 && d2 > 0 {
                        openNotes[d1, default: []].append(absTick)
                    } else if cmd == 0x80 || (cmd == 0x90 && d2 == 0) {
                        if var starts = openNotes[d1], !starts.isEmpty {
                            let sTick = starts.removeFirst()
                            openNotes[d1] = starts
                            let endTick = max(sTick + Int(ppq * 0.15), absTick)
                            rawNotes.append(RawNote(midi: d1, startTick: sTick, endTick: endTick, trackIdx: tIdx))
                        }
                    }
                }
            }
            offset = trkEnd
        }

        tempos.sort { $0.tick < $1.tick }
        func tickToSec(_ tick: Int) -> Double {
            var sec = 0.0
            var lastTick = 0
            var curUs = 500_000.0
            for te in tempos {
                if te.tick >= tick { break }
                sec += (Double(te.tick - lastTick) / ppq) * (curUs / 1_000_000.0)
                lastTick = te.tick
                curUs = te.usPerQuarter
            }
            sec += (Double(tick - lastTick) / ppq) * (curUs / 1_000_000.0)
            return sec
        }

        let sorted = rawNotes.sorted {
            if $0.startTick == $1.startTick { return $0.midi < $1.midi }
            return $0.startTick < $1.startTick
        }

        var events: [SynthesiaNoteEvent] = []
        events.reserveCapacity(min(sorted.count, 4000))
        for (idx, rn) in sorted.prefix(4000).enumerated() {
            let sSec = tickToSec(rn.startTick)
            let eSec = max(sSec + 0.08, tickToSec(rn.endTick))
            events.append(SynthesiaNoteEvent(
                id: idx,
                midi: rn.midi,
                startSec: sSec,
                durationSec: min(8.0, eSec - sSec),
                isLeftHand: rn.midi < 60,
                label: noteLabel(rn.midi),
                chordName: noteLabel(rn.midi)
            ))
        }
        return events
    }

    private static func readUInt16(_ b: [UInt8], at i: Int) -> UInt16 {
        (UInt16(b[i]) << 8) | UInt16(b[i + 1])
    }

    private static func readUInt32(_ b: [UInt8], at i: Int) -> UInt32 {
        (UInt32(b[i]) << 24) | (UInt32(b[i + 1]) << 16) | (UInt32(b[i + 2]) << 8) | UInt32(b[i + 3])
    }

    private static func readVLQ(_ b: [UInt8], from start: Int, limit: Int) -> (Int, Int) {
        var val = 0
        var i = start
        var count = 0
        while i < limit && count < 4 {
            let byte = b[i]
            i += 1
            count += 1
            val = (val << 7) | Int(byte & 0x7F)
            if (byte & 0x80) == 0 { break }
        }
        return (val, i)
    }
}

// MARK: - Worship Song Chord-to-Synthesia Generator (All 165+ Songs)

enum WorshipChordSynthesiaGenerator {
    private static let rootSemitones: [(String, Int)] = [
        ("C#", 1), ("Db", 1), ("D#", 3), ("Eb", 3), ("F#", 6), ("Gb", 6), ("G#", 8), ("Ab", 8), ("A#", 10), ("Bb", 10),
        ("C", 0), ("D", 2), ("E", 4), ("F", 5), ("G", 7), ("A", 9), ("B", 11)
    ]

    static func parseChordVoicing(_ rawChord: String) -> (bass: [UInt8], treble: [UInt8]) {
        let trimmed = rawChord.trimmingCharacters(in: .whitespacesAndNewlines)
        let slashParts = trimmed.split(separator: "/", maxSplits: 1).map(String.init)
        let mainPart = slashParts.first ?? "C"
        let bassOverrideStr = slashParts.count > 1 ? slashParts[1] : nil

        var rootPc = 0
        var quality = mainPart
        for (sym, pc) in rootSemitones {
            if mainPart.hasPrefix(sym) {
                rootPc = pc
                quality = String(mainPart.dropFirst(sym.count))
                break
            }
        }

        var bassPc = rootPc
        if let bStr = bassOverrideStr {
            for (sym, pc) in rootSemitones where bStr.hasPrefix(sym) {
                bassPc = pc
                break
            }
        }

        let lhRoot = UInt8(36 + bassPc)
        let lhFifth = UInt8(min(59, Int(lhRoot) + 7))

        let lowerQ = quality.lowercased()
        let isMinor = lowerQ.hasPrefix("m") && !lowerQ.hasPrefix("maj")
        let isSus2 = lowerQ.contains("sus2") || lowerQ == "2" || lowerQ.contains("add2")
        let isSus4 = lowerQ.contains("sus4") || lowerQ.contains("sus")
        let isDim = lowerQ.contains("dim")
        let hasMaj7 = lowerQ.contains("maj7")
        let has7 = lowerQ.contains("7") && !hasMaj7
        let hasAdd9 = lowerQ.contains("add9") || lowerQ.contains("9")

        var intervals: [Int]
        if isDim { intervals = [0, 3, 6] }
        else if isSus2 { intervals = [0, 2, 7] }
        else if isSus4 { intervals = [0, 5, 7] }
        else if isMinor { intervals = [0, 3, 7] }
        else { intervals = [0, 4, 7] }

        if hasMaj7 { intervals.append(11) }
        else if has7 { intervals.append(10) }
        else if hasAdd9 { intervals.append(14) }
        else { intervals.append(12) }

        let rhBase = 60 + rootPc
        let treble = intervals.map { UInt8(max(48, min(88, rhBase + $0))) }
        return ([lhRoot, lhFifth], treble)
    }

    static func generateTrack(
        chords: [String],
        bpm: Int,
        barsPerChord: Int
    ) -> (events: [SynthesiaNoteEvent], chordDurationsSec: Double) {
        let safeChords = chords.isEmpty ? ["C", "G", "Am", "F"] : chords
        let safeBpm = max(45, min(180, bpm))
        let beatSec = 60.0 / Double(safeBpm)
        let barSec = beatSec * 4.0
        let chordSec = barSec * Double(max(1, min(4, barsPerChord)))

        var events: [SynthesiaNoteEvent] = []
        var nextId = 0

        for (cIdx, ch) in safeChords.enumerated() {
            let baseStart = Double(cIdx) * chordSec
            let voicing = parseChordVoicing(ch)

            for (lIdx, m) in voicing.bass.enumerated() {
                events.append(SynthesiaNoteEvent(
                    id: nextId,
                    midi: m,
                    startSec: baseStart + Double(lIdx) * 0.04,
                    durationSec: max(0.35, chordSec * 0.92),
                    isLeftHand: true,
                    label: StandardMIDIFileParser.noteLabel(m),
                    chordName: ch
                ))
                nextId += 1
            }

            for m in voicing.treble {
                events.append(SynthesiaNoteEvent(
                    id: nextId,
                    midi: m,
                    startSec: baseStart,
                    durationSec: max(0.35, beatSec * 1.85),
                    isLeftHand: false,
                    label: StandardMIDIFileParser.noteLabel(m),
                    chordName: ch
                ))
                nextId += 1
            }

            if chordSec >= beatSec * 3.5 {
                let pulseStart = baseStart + beatSec * 2.0
                for (rIdx, m) in voicing.treble.enumerated() {
                    events.append(SynthesiaNoteEvent(
                        id: nextId,
                        midi: m,
                        startSec: pulseStart + Double(rIdx) * (beatSec * 0.12),
                        durationSec: max(0.28, beatSec * 1.55),
                        isLeftHand: false,
                        label: StandardMIDIFileParser.noteLabel(m),
                        chordName: ch
                    ))
                    nextId += 1
                }
            }
        }

        return (events, chordSec)
    }
}

// MARK: - Synthesia Practice Manager (Auto-Advance, Manual Step & Wait Mode)

@MainActor
final class SynthesiaPracticeManager: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var mode: PracticeAdvanceMode = .autoAdvance
    @Published var waitForKeys: Bool = false
    @Published var handFilter: PracticeHandFilter = .both
    @Published var soundGuideEnabled: Bool = true
    @Published var speedScale: Double = 1.0
    @Published var barsPerChord: Int = 1
    @Published var currentChordIndex: Int = 0
    @Published var currentTimeSec: Double = 0.0
    @Published var totalDurationSec: Double = 16.0
    @Published var notes: [SynthesiaNoteEvent] = []
    @Published var activeChords: [String] = ["C", "G", "Am", "F"]
    @Published var loadedMidiTitle: String? = nil
    @Published var targetMidiNotes: Set<UInt8> = []
    @Published var waitingForHit: Bool = false
    @Published var statusBanner: String = "Ready · Select Auto or Manual"

    private var chordDurationSec: Double = 3.15
    private var playedGuideIds = Set<Int>()
    private var matchedWaitNotes = Set<UInt8>()
    private var tickTimer: Timer? = nil
    private var lastTickUptime: TimeInterval = 0
    private weak var boundAudio: WorshipAudioEngine? = nil

    func bindAudioEngine(_ engine: WorshipAudioEngine) {
        self.boundAudio = engine
        engine.onNotePlayedHook = { [weak self] midi in
            self?.registerPlayedNote(midi)
        }
    }

    func syncToSong(title: String, chords: [String], bpm: Int) {
        guard loadedMidiTitle == nil else { return }
        let safeChords = chords.isEmpty ? ["C", "G", "Am", "F"] : chords
        activeChords = safeChords
        let built = WorshipChordSynthesiaGenerator.generateTrack(chords: safeChords, bpm: bpm, barsPerChord: barsPerChord)
        notes = built.events
        chordDurationSec = max(0.8, built.chordDurationsSec)
        totalDurationSec = max(1.0, chordDurationSec * Double(safeChords.count))
        if currentChordIndex >= safeChords.count { currentChordIndex = 0 }
        updateTargetsForCurrentState()
        statusBanner = "\(title) · \(mode.rawValue)"
    }

    func clearCustomMIDI(songTitle: String, chords: [String], bpm: Int) {
        stop()
        loadedMidiTitle = nil
        syncToSong(title: songTitle, chords: chords, bpm: bpm)
    }

    func loadMIDIFile(url: URL) -> Bool {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            statusBanner = "Could not read MIDI file"
            return false
        }
        return loadMIDIData(data, title: url.deletingPathExtension().lastPathComponent)
    }

    @discardableResult
    func loadMIDIData(_ data: Data, title: String) -> Bool {
        let parsed = StandardMIDIFileParser.parse(data)
        guard !parsed.isEmpty else {
            statusBanner = "No playable notes found in .mid"
            return false
        }
        stop()
        loadedMidiTitle = title
        notes = parsed
        let maxEnd = parsed.map { $0.startSec + $0.durationSec }.max() ?? 16.0
        totalDurationSec = max(2.0, maxEnd)
        currentTimeSec = 0.0
        currentChordIndex = 0
        playedGuideIds.removeAll()
        updateTargetsForCurrentState()
        statusBanner = "MIDI Loaded: \(title) (\(parsed.count) notes)"
        return true
    }

    func togglePlay() {
        if isPlaying {
            pause()
        } else {
            if mode == .manual {
                mode = .autoAdvance
            }
            startPlayback()
        }
    }

    func startPlayback() {
        guard !notes.isEmpty else { return }
        isPlaying = true
        waitingForHit = false
        matchedWaitNotes.removeAll()
        lastTickUptime = ProcessInfo.processInfo.systemUptime
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.stepPlaybackFrame()
            }
        }
    }

    func pause() {
        isPlaying = false
        waitingForHit = false
        tickTimer?.invalidate()
        tickTimer = nil
    }

    func stop() {
        pause()
        currentTimeSec = 0.0
        currentChordIndex = 0
        playedGuideIds.removeAll()
        matchedWaitNotes.removeAll()
        updateTargetsForCurrentState()
    }

    func stepManualChord(delta: Int) {
        pause()
        mode = .manual
        guard !activeChords.isEmpty else { return }
        let next = (currentChordIndex + delta + activeChords.count) % activeChords.count
        jumpToChord(index: next, previewAudio: soundGuideEnabled)
    }

    func jumpToChord(index: Int, previewAudio: Bool = true) {
        guard !activeChords.isEmpty else { return }
        let clamped = max(0, min(activeChords.count - 1, index))
        currentChordIndex = clamped
        currentTimeSec = Double(clamped) * chordDurationSec
        playedGuideIds.removeAll()
        matchedWaitNotes.removeAll()
        waitingForHit = false
        updateTargetsForCurrentState()
        if previewAudio, let eng = boundAudio {
            let targets = Array(targetMidiNotes).sorted()
            for m in targets {
                eng.noteOn(midiNote: m, velocity: 82)
            }
            Task { @MainActor [weak eng] in
                try? await Task.sleep(nanoseconds: 550_000_000)
                for m in targets { eng?.noteOff(midiNote: m) }
            }
        }
    }

    func registerPlayedNote(_ midi: UInt8) {
        guard waitingForHit || (mode == .manual && waitForKeys) else { return }
        let playedPC = midi % 12
        for t in targetMidiNotes where (t % 12) == playedPC {
            matchedWaitNotes.insert(t)
        }
        let needed = max(1, min(2, targetMidiNotes.count))
        if matchedWaitNotes.count >= needed {
            matchedWaitNotes.removeAll()
            if waitingForHit {
                waitingForHit = false
                currentTimeSec += 0.06
            } else if mode == .manual && waitForKeys {
                let next = (currentChordIndex + 1) % max(1, activeChords.count)
                jumpToChord(index: next, previewAudio: false)
            }
        }
    }

    func visibleNotes(lookaheadSec: Double = 3.2) -> [SynthesiaNoteEvent] {
        let minT = currentTimeSec - 0.18
        let maxT = currentTimeSec + lookaheadSec
        return notes.filter { ev in
            let handOK = (handFilter == .both) || (handFilter == .leftHand && ev.isLeftHand) || (handFilter == .rightHand && !ev.isLeftHand)
            return handOK && (ev.startSec + ev.durationSec) >= minT && ev.startSec <= maxT
        }
    }

    private func stepPlaybackFrame() {
        guard isPlaying else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(0.1, max(0.0, now - lastTickUptime)) * speedScale
        lastTickUptime = now

        if waitForKeys && waitingForHit {
            return
        }

        let prevT = currentTimeSec
        var nextT = prevT + dt
        if nextT >= totalDurationSec {
            nextT = 0.0
            playedGuideIds.removeAll()
        }
        currentTimeSec = nextT

        if loadedMidiTitle == nil && chordDurationSec > 0.2 && !activeChords.isEmpty {
            let idx = Int(floor(nextT / chordDurationSec)) % activeChords.count
            if idx != currentChordIndex {
                currentChordIndex = idx
            }
        }

        let filtered = notes.filter { ev in
            let handOK = (handFilter == .both) || (handFilter == .leftHand && ev.isLeftHand) || (handFilter == .rightHand && !ev.isLeftHand)
            return handOK && ev.startSec >= prevT && ev.startSec <= nextT
        }

        if !filtered.isEmpty {
            if waitForKeys {
                targetMidiNotes = Set(filtered.map { $0.midi })
                matchedWaitNotes.removeAll()
                waitingForHit = true
                return
            }
            if soundGuideEnabled, let eng = boundAudio {
                for ev in filtered where !playedGuideIds.contains(ev.id) {
                    playedGuideIds.insert(ev.id)
                    eng.noteOn(midiNote: ev.midi, velocity: ev.isLeftHand ? 74 : 84)
                    let durNs = UInt64(max(0.12, min(2.2, ev.durationSec / max(0.25, speedScale))) * 1_000_000_000)
                    let midiVal = ev.midi
                    Task { @MainActor [weak eng] in
                        try? await Task.sleep(nanoseconds: durNs)
                        eng?.noteOff(midiNote: midiVal)
                    }
                }
            }
        }

        updateTargetsForCurrentState()
    }

    private func updateTargetsForCurrentState() {
        if loadedMidiTitle == nil && mode == .manual && !activeChords.isEmpty {
            let ch = activeChords[min(currentChordIndex, activeChords.count - 1)]
            let v = WorshipChordSynthesiaGenerator.parseChordVoicing(ch)
            switch handFilter {
            case .both: targetMidiNotes = Set(v.bass + v.treble)
            case .leftHand: targetMidiNotes = Set(v.bass)
            case .rightHand: targetMidiNotes = Set(v.treble)
            }
            return
        }

        let window = notes.filter { ev in
            let handOK = (handFilter == .both) || (handFilter == .leftHand && ev.isLeftHand) || (handFilter == .rightHand && !ev.isLeftHand)
            return handOK && ev.startSec <= currentTimeSec + 0.16 && (ev.startSec + ev.durationSec) >= currentTimeSec - 0.05
        }
        targetMidiNotes = Set(window.map { $0.midi })
    }
}

// MARK: - In-App Online Open-Source MIDI & Worship Song Search Service

@MainActor
final class OnlineMidiSearchService: ObservableObject {
    @Published var query: String = "Amazing Grace"
    @Published var selectedSource: OnlineSearchSource = .githubMidi
    @Published var results: [OnlineWorshipSearchResult] = []
    @Published var isSearching: Bool = false
    @Published var statusMessage: String = "Search open-source MIDI files & worship songs online"

    func performSearch() {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        isSearching = true
        statusMessage = "Searching \(selectedSource.rawValue) for \"\(q)\"..."

        let src = selectedSource
        Task {
            do {
                let items: [OnlineWorshipSearchResult]
                switch src {
                case .githubMidi:
                    items = try await searchGitHubMIDI(query: q)
                case .archiveMidi:
                    items = try await searchArchiveMIDI(query: q)
                case .worshipSongs:
                    items = try await searchWorshipSongsITunes(query: q)
                }
                self.results = items
                self.statusMessage = items.isEmpty
                    ? "No direct hits for \"\(q)\" — try another title or open BitMidi/MuseScore below."
                    : "Found \(items.count) results for \"\(q)\""
            } catch {
                self.statusMessage = "Online search error: \(error.localizedDescription)"
            }
            self.isSearching = false
        }
    }

    private func searchGitHubMIDI(query: String) async throws -> [OnlineWorshipSearchResult] {
        let enc = (query + " midi worship piano").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "https://api.github.com/search/repositories?q=\(enc)&per_page=10") else { return [] }
        var req = URLRequest(url: url)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, _) = try await URLSession.shared.data(for: req)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = obj["items"] as? [[String: Any]] else { return [] }

        return items.compactMap { item in
            guard let fullName = item["full_name"] as? String,
                  let htmlUrl = item["html_url"] as? String else { return nil }
            let desc = (item["description"] as? String) ?? "Open-source MIDI / Synthesia repository"
            return OnlineWorshipSearchResult(
                id: "gh_\(fullName)",
                title: fullName,
                subtitle: desc,
                source: .githubMidi,
                midiDownloadURL: nil,
                webURL: URL(string: htmlUrl),
                suggestedKey: "C",
                suggestedBpm: 76
            )
        }
    }

    private func searchArchiveMIDI(query: String) async throws -> [OnlineWorshipSearchResult] {
        let rawQ = "(\(query)) AND (format:MIDI OR mediatype:audio)"
        let enc = rawQ.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "https://archive.org/advancedsearch.php?q=\(enc)&fl[]=identifier&fl[]=title&fl[]=creator&rows=12&page=1&output=json") else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let resp = obj["response"] as? [String: Any],
              let docs = resp["docs"] as? [[String: Any]] else { return [] }

        return docs.compactMap { doc in
            guard let id = doc["identifier"] as? String else { return nil }
            let title = (doc["title"] as? String) ?? id
            let creator = (doc["creator"] as? String) ?? "Internet Archive"
            return OnlineWorshipSearchResult(
                id: "ia_\(id)",
                title: title,
                subtitle: "Archive.org · \(creator)",
                source: .archiveMidi,
                midiDownloadURL: nil,
                webURL: URL(string: "https://archive.org/details/\(id)"),
                suggestedKey: "G",
                suggestedBpm: 74
            )
        }
    }

    private func searchWorshipSongsITunes(query: String) async throws -> [OnlineWorshipSearchResult] {
        let enc = (query + " worship").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "https://itunes.apple.com/search?term=\(enc)&entity=song&limit=14") else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = obj["results"] as? [[String: Any]] else { return [] }

        return items.compactMap { item in
            guard let track = item["trackName"] as? String,
                  let artist = item["artistName"] as? String else { return nil }
            let tid = (item["trackId"] as? Int) ?? track.hashValue
            let viewUrl = (item["trackViewUrl"] as? String).flatMap { URL(string: $0) }
            return OnlineWorshipSearchResult(
                id: "it_\(tid)",
                title: track,
                subtitle: artist,
                source: .worshipSongs,
                midiDownloadURL: nil,
                webURL: viewUrl,
                suggestedKey: "G",
                suggestedBpm: 76
            )
        }
    }
}
