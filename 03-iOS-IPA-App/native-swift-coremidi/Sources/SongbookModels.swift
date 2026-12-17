import Foundation
import Combine
import SwiftUI

// MARK: - Themes & Multi-Language (Feature Parity with Web / Windows v6.0.9)

enum StudioTheme: String, CaseIterable, Identifiable, Codable {
    case gold = "gold"
    case modern = "modern"
    case worship = "worship"
    case black = "black"
    case emerald = "emerald"
    case rose = "rose"
    case ivory = "ivory"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gold: return "Gold — Sanctuary Obsidian"
        case .modern: return "Modern — Studio Slate & Cyan"
        case .worship: return "Worship — Royal Cathedral Indigo"
        case .black: return "Black — Pure OLED Pitch Black"
        case .emerald: return "Emerald — Forest Sanctuary"
        case .rose: return "Rose — Warm Velvet Dusk"
        case .ivory: return "Ivory — Light Editorial Studio"
        }
    }

    var isLight: Bool { self == .ivory }

    var bgObsidian: Color {
        switch self {
        case .gold: return Color(red: 0.024, green: 0.027, blue: 0.039)
        case .modern: return Color(red: 0.039, green: 0.055, blue: 0.086)
        case .worship: return Color(red: 0.035, green: 0.027, blue: 0.082)
        case .black: return Color.black
        case .emerald: return Color(red: 0.024, green: 0.051, blue: 0.043)
        case .rose: return Color(red: 0.059, green: 0.031, blue: 0.047)
        case .ivory: return Color(red: 0.961, green: 0.945, blue: 0.914)
        }
    }

    var bgPanel: Color {
        switch self {
        case .gold: return Color(red: 0.059, green: 0.071, blue: 0.110)
        case .modern: return Color(red: 0.078, green: 0.106, blue: 0.157)
        case .worship: return Color(red: 0.078, green: 0.063, blue: 0.165)
        case .black: return Color(red: 0.067, green: 0.067, blue: 0.078)
        case .emerald: return Color(red: 0.047, green: 0.094, blue: 0.078)
        case .rose: return Color(red: 0.106, green: 0.059, blue: 0.086)
        case .ivory: return Color.white
        }
    }

    var accentBright: Color {
        switch self {
        case .gold: return Color(red: 0.961, green: 0.843, blue: 0.498)
        case .modern: return Color(red: 0.220, green: 0.741, blue: 0.973)
        case .worship: return Color(red: 0.769, green: 0.710, blue: 0.992)
        case .black: return Color(red: 0.961, green: 0.843, blue: 0.498)
        case .emerald: return Color(red: 0.290, green: 0.871, blue: 0.502)
        case .rose: return Color(red: 0.984, green: 0.443, blue: 0.522)
        case .ivory: return Color(red: 0.706, green: 0.478, blue: 0.094)
        }
    }

    var accentPrimary: Color {
        switch self {
        case .gold, .black: return Color(red: 0.831, green: 0.686, blue: 0.216)
        case .modern: return Color(red: 0.055, green: 0.647, blue: 0.914)
        case .worship: return Color(red: 0.545, green: 0.361, blue: 0.965)
        case .emerald: return Color(red: 0.063, green: 0.725, blue: 0.506)
        case .rose: return Color(red: 0.882, green: 0.114, blue: 0.282)
        case .ivory: return Color(red: 0.631, green: 0.412, blue: 0.071)
        }
    }

    var primaryText: Color {
        isLight ? Color(red: 0.11, green: 0.098, blue: 0.090) : Color(red: 0.969, green: 0.957, blue: 0.929)
    }

    var mutedText: Color {
        isLight ? Color(red: 0.38, green: 0.35, blue: 0.32) : Color(red: 0.580, green: 0.620, blue: 0.702)
    }
}

enum StudioLanguage: String, CaseIterable, Identifiable, Codable {
    case en = "en"
    case tl = "tl"
    case es = "es"
    case zh = "zh"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .en: return "English (EN)"
        case .tl: return "Tagalog (TL)"
        case .es: return "Español (ES)"
        case .zh: return "繁體中文 (ZH)"
        }
    }

    var tabPads: String {
        switch self { case .tl: return "Pads"; case .es: return "Pads"; case .zh: return "鋪底"; default: return "Pads" }
    }
    var tabKeys: String {
        switch self { case .tl: return "Keys/FX"; case .es: return "Teclas/FX"; case .zh: return "琴鍵/效果"; default: return "Keys & FX" }
    }
    var tabBeats: String {
        switch self { case .tl: return "Beat"; case .es: return "Ritmo"; case .zh: return "節奏"; default: return "Beats" }
    }
    var tabSongs: String {
        switch self { case .tl: return "Kanta"; case .es: return "Canciones"; case .zh: return "詩歌"; default: return "Songs" }
    }
    var tabSetlist: String {
        switch self { case .tl: return "Lineup"; case .es: return "Lista"; case .zh: return "歌單"; default: return "Setlist" }
    }
    var styleTitle: String {
        switch self {
        case .tl: return "Hitsura, Wika at Audio/MIDI"
        case .es: return "Apariencia, Idioma y Audio/MIDI"
        case .zh: return "介面外觀、語言與 Audio/MIDI"
        default: return "Studio Style, Audio & MIDI"
        }
    }
}

// MARK: - Songbook, Presets, Beat Patterns & Quotes Models

enum SongCategory: String, CaseIterable, Identifiable, Codable {
    case all = "All"
    case worshipEN = "Worship EN"
    case worshipTL = "Tagalog"
    case hymns = "Hymns"
    case contemporary = "Contemporary"

    var id: String { rawValue }
}

struct WorshipSong: Identifiable, Hashable, Codable {
    let id: String
    let category: SongCategory
    let title: String
    let artist: String
    let originalKey: String
    let bpm: Int
    let voiceA: String
    let voiceB: String
    let padMode: String
    let padTimbre: String
    let chords: [String]
    let lyricSnippet: String
    let fullSheet: String?
}

struct StudioScenePreset: Identifiable, Hashable {
    let id: String
    let genre: String
    let name: String
    let va: String
    let vb: String
    let ka: Int
    let kb: Int
    let rev: Int
    let dly: Int
    let swell: Int
    let padMode: String
    let padTimbre: String
    let beat: String
    let bpm: Int
}

struct BeatPatternPreset: Identifiable, Hashable {
    let id: String
    let name: String
    let bpm: Int
    let swing: Int
    let kit: String
    let kick: [Int]
    let snare: [Int]
    let hat: [Int]
    let perc: [Int]
}

struct WorshipQuote: Identifiable, Hashable {
    var id: String { ref + "|" + type }
    let type: String
    let text: String
    let ref: String
}

struct SetlistItem: Identifiable, Hashable, Codable {
    let id: UUID
    let songId: String
    var customKey: String

    init(id: UUID = UUID(), songId: String, customKey: String) {
        self.id = id
        self.songId = songId
        self.customKey = customKey
    }
}

struct SanctuaryTemplateV2: Codable {
    struct PresetData: Codable {
        var name: String
        var genre: String
        var va: String
        var vb: String
        var ka: Int
        var kb: Int
        var rev: Int
        var dly: Int
        var swell: Int
        var padMode: String
        var padTimbre: String
        var bpm: Int
    }
    var format: String
    var exportedAt: String
    var bpm: Int
    var preset: PresetData
    var grid: [String: [Int]]
}

enum ChordTransposer {
    static let chromaticNotes = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    static let noteIndexMap: [String: Int] = [
        "C": 0, "C#": 1, "Db": 1,
        "D": 2, "D#": 3, "Eb": 3,
        "E": 4, "Fb": 4,
        "F": 5, "E#": 5, "F#": 6, "Gb": 6,
        "G": 7, "G#": 8, "Ab": 8,
        "A": 9, "A#": 10, "Bb": 10,
        "B": 11, "Cb": 11
    ]

    static func padIndex(forKey key: String) -> (index: Int, isMajor: Bool) {
        let isMinor = key.hasSuffix("m")
        let root = isMinor ? String(key.dropLast()) : key
        let idx = noteIndexMap[root] ?? 0
        return (idx, !isMinor)
    }

    static func transposeChord(_ chord: String, semitones: Int) -> String {
        guard semitones != 0 else { return chord }
        return chord.split(separator: "/").map { part in
            transposeSingle(String(part), semitones: semitones)
        }.joined(separator: "/")
    }

    private static func transposeSingle(_ token: String, semitones: Int) -> String {
        guard let first = token.first, "ABCDEFG".contains(first) else { return token }
        var root = String(first)
        var restIndex = token.index(after: token.startIndex)
        if restIndex < token.endIndex && (token[restIndex] == "#" || token[restIndex] == "b") {
            root.append(token[restIndex])
            restIndex = token.index(after: restIndex)
        }
        guard let idx = noteIndexMap[root] else { return token }
        let newIdx = (idx + semitones + 120) % 12
        return chromaticNotes[newIdx] + String(token[restIndex...])
    }

    static func transposeKey(_ key: String, semitones: Int) -> String {
        let isMinor = key.hasSuffix("m")
        let root = isMinor ? String(key.dropLast()) : key
        let shifted = transposeSingle(root, semitones: semitones)
        return isMinor ? shifted + "m" : shifted
    }

    static func semitoneDelta(from sourceKey: String, to targetKey: String) -> Int {
        let src = padIndex(forKey: sourceKey).index
        let dst = padIndex(forKey: targetKey).index
        var diff = (dst - src + 12) % 12
        if diff > 6 { diff -= 12 }
        return diff
    }

    private static func isStandaloneChordLine(_ line: String) -> Bool {
        let tokens = line.trimmingCharacters(in: .whitespaces).split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard !tokens.isEmpty else { return false }
        let pattern = "^[A-G][#b]?(?:m|maj|min|sus|dim|aug|add|M)?\\d*(?:/[A-G][#b]?)?$"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        return tokens.allSatisfy { tok in
            if tok == "|" || tok == "-" { return true }
            let ns = tok as NSString
            return regex.firstMatch(in: tok, range: NSRange(location: 0, length: ns.length)) != nil
        }
    }

    static func transposeSheet(_ text: String, semitones: Int) -> String {
        guard semitones != 0 else { return text }
        let bracketRegex = try? NSRegularExpression(pattern: "\\[([A-G][#b]?[^\\]]*)\\]")
        let chordRegex = try? NSRegularExpression(pattern: "[A-G][#b]?(?:m|maj|min|sus|dim|aug|add|M)?\\d*(?:/[A-G][#b]?)?")

        return text.components(separatedBy: "\n").map { rawLine in
            if let bRe = bracketRegex, bRe.firstMatch(in: rawLine, range: NSRange(location: 0, length: (rawLine as NSString).length)) != nil {
                var res = rawLine
                let matches = bRe.matches(in: rawLine, range: NSRange(location: 0, length: (rawLine as NSString).length))
                for m in matches.reversed() {
                    if let r = Range(m.range(at: 1), in: res) {
                        res.replaceSubrange(r, with: transposeChord(String(res[r]), semitones: semitones))
                    }
                }
                return res
            }
            if isStandaloneChordLine(rawLine), let cRe = chordRegex {
                var res = rawLine
                let matches = cRe.matches(in: rawLine, range: NSRange(location: 0, length: (rawLine as NSString).length))
                for m in matches.reversed() {
                    if let r = Range(m.range, in: res) {
                        res.replaceSubrange(r, with: transposeChord(String(res[r]), semitones: semitones))
                    }
                }
                return res
            }
            return rawLine
        }.joined(separator: "\n")
    }
}

final class SongbookStore: ObservableObject {
    @Published var currentSong: WorshipSong
    @Published var setlist: [SetlistItem] = []
    @Published var activeSetlistIndex: Int = 0
    @Published var syncAllKeys: Bool = false
    @Published var masterKeyIndex: Int = 0
    @Published var customLyrics: [String: String] = [:]

    private let setlistKey = "sanctuary88_native_setlist_v600"
    private let legacySetlistKey = "sanctuary88_native_setlist_v42"
    private let lyricsKey = "sanctuary88_native_lyrics_v600"
    private let legacyLyricsKey = "sanctuary88_native_lyrics_v42"

    static let quotes: [WorshipQuote] = [
        WorshipQuote(type: "scripture", text: "Yet a time is coming and has now come when the true worshipers will worship the Father in the Spirit and in truth, for they are the kind of worshipers the Father seeks.", ref: "John 4:23–24"),
        WorshipQuote(type: "scripture", text: "Come, let us sing for joy to the Lord; let us shout aloud to the Rock of our salvation. Let us come before him with thanksgiving and extol him with music and song.", ref: "Psalm 95:1–2"),
        WorshipQuote(type: "pastor", text: "I can safely say, on the authority of all that is revealed in the Word of God, that any man or woman on this earth who is bored and turned off by worship is not ready for heaven.", ref: "A.W. Tozer"),
        WorshipQuote(type: "scripture", text: "Enter his gates with thanksgiving and his courts with praise; give thanks to him and praise his name.", ref: "Psalm 100:4"),
        WorshipQuote(type: "pastor", text: "In commanding us to glorify Him, God is inviting us to enjoy Him.", ref: "C.S. Lewis"),
        WorshipQuote(type: "scripture", text: "Let the message of Christ dwell among you richly as you teach and admonish one another with all wisdom through psalms, hymns, and songs from the Spirit, singing to God with gratitude in your hearts.", ref: "Colossians 3:16"),
        WorshipQuote(type: "pastor", text: "The heart of worship is never about a song or a sound—it is all about Jesus, and returning to the wonder of who He is.", ref: "Matt Redman"),
        WorshipQuote(type: "scripture", text: "Be still, and know that I am God; I will be exalted among the nations, I will be exalted in the earth.", ref: "Psalm 46:10"),
        WorshipQuote(type: "pastor", text: "Next to the Word of God, the noble art of music is the greatest treasure in the world.", ref: "Martin Luther"),
        WorshipQuote(type: "scripture", text: "Sing to him a new song; play skillfully, and shout for joy.", ref: "Psalm 33:3"),
        WorshipQuote(type: "pastor", text: "To sing is to pray twice; when love meets melody, the soul rises toward its Creator.", ref: "St. Augustine"),
        WorshipQuote(type: "scripture", text: "Let everything that has breath praise the Lord. Praise the Lord.", ref: "Psalm 150:6")
    ]

    static let studioPresets: [StudioScenePreset] = [
        StudioScenePreset(id: "w_prayer", genre: "worship", name: "Intimate Altar Prayer", va: "feltPiano", vb: "shimmerPad", ka: 80, kb: 55, rev: 64, dly: 24, swell: 68, padMode: "breath", padTimbre: "sanctuary", beat: "worshipAnthem", bpm: 68),
        StudioScenePreset(id: "w_anthem", genre: "worship", name: "Sunday Arena Anthem", va: "concertGrand", vb: "analogStrings", ka: 90, kb: 54, rev: 46, dly: 34, swell: 92, padMode: "anthem1", padTimbre: "sanctuary", beat: "worshipAnthem", bpm: 76),
        StudioScenePreset(id: "w_soak", genre: "worship", name: "Prophetic Shimmer Soak", va: "bellChime", vb: "shimmerPad", ka: 65, kb: 72, rev: 78, dly: 42, swell: 75, padMode: "evolving", padTimbre: "sanctuary", beat: "worshipAnthem", bpm: 64),
        StudioScenePreset(id: "g_organ", genre: "gospel", name: "Sunday Hammond Shout", va: "rhodesEp", vb: "warmOrgan", ka: 82, kb: 68, rev: 36, dly: 16, swell: 94, padMode: "neosoul", padTimbre: "gospel", beat: "gospelPocket", bpm: 88),
        StudioScenePreset(id: "g_neosoul", genre: "gospel", name: "Velvet Neo-Soul Rhodes", va: "rhodesEp", vb: "choirAahs", ka: 88, kb: 40, rev: 42, dly: 28, swell: 76, padMode: "neosoul", padTimbre: "lofi", beat: "gospelPocket", bpm: 82),
        StudioScenePreset(id: "g_brass", genre: "gospel", name: "Gospel Horn Section", va: "brassSection", vb: "warmOrgan", ka: 86, kb: 48, rev: 34, dly: 18, swell: 95, padMode: "anthem1", padTimbre: "gospel", beat: "gospelPocket", bpm: 96),
        StudioScenePreset(id: "l_rain", genre: "lofi", name: "Rainy Tokyo Felt Keys", va: "feltPiano", vb: "shimmerPad", ka: 86, kb: 32, rev: 48, dly: 32, swell: 58, padMode: "lofi", padTimbre: "lofi", beat: "lofiChill", bpm: 76),
        StudioScenePreset(id: "l_wurli", genre: "lofi", name: "Dusty Tape Wurlitzer", va: "wurliEp", vb: "none", ka: 90, kb: 0, rev: 38, dly: 36, swell: 62, padMode: "lofi", padTimbre: "lofi", beat: "lofiChill", bpm: 80),
        StudioScenePreset(id: "l_cafe", genre: "lofi", name: "Midnight Jazz Lounge", va: "concertGrand", vb: "subOctave", ka: 84, kb: 45, rev: 35, dly: 15, swell: 74, padMode: "neosoul", padTimbre: "lofi", beat: "lofiChill", bpm: 85),
        StudioScenePreset(id: "h_trap", genre: "hiphop", name: "Dark Metro 808 Bells", va: "bellChime", vb: "subOctave", ka: 78, kb: 70, rev: 56, dly: 38, swell: 80, padMode: "cinematic", padTimbre: "cyber", beat: "trap808", bpm: 138),
        StudioScenePreset(id: "h_drill", genre: "hiphop", name: "London Drill Choir", va: "feltPiano", vb: "choirAahs", ka: 82, kb: 62, rev: 52, dly: 25, swell: 84, padMode: "cinematic", padTimbre: "cinema", beat: "trap808", bpm: 142),
        StudioScenePreset(id: "h_boom", genre: "hiphop", name: "90s Boom-Bap Rhodes", va: "rhodesEp", vb: "subOctave", ka: 88, kb: 52, rev: 28, dly: 22, swell: 72, padMode: "lofi", padTimbre: "lofi", beat: "lofiChill", bpm: 92),
        StudioScenePreset(id: "e_prog", genre: "edm", name: "Festival Supersaw Anthem", va: "supersawLead", vb: "analogStrings", ka: 85, kb: 55, rev: 54, dly: 40, swell: 98, padMode: "anthem1", padTimbre: "analog", beat: "houseFour", bpm: 126),
        StudioScenePreset(id: "e_deep", genre: "edm", name: "Ibiza Deep House Organ", va: "warmOrgan", vb: "subOctave", ka: 84, kb: 60, rev: 42, dly: 34, swell: 82, padMode: "revival", padTimbre: "analog", beat: "houseFour", bpm: 122),
        StudioScenePreset(id: "e_dnb", genre: "edm", name: "Liquid DnB Atmospheric", va: "rhodesEp", vb: "shimmerPad", ka: 80, kb: 65, rev: 60, dly: 44, swell: 88, padMode: "revival", padTimbre: "sanctuary", beat: "drumAndBass", bpm: 172),
        StudioScenePreset(id: "a_lagos", genre: "afro", name: "Lagos Sunset Pluck", va: "pluckSynth", vb: "shimmerPad", ka: 88, kb: 44, rev: 40, dly: 36, swell: 86, padMode: "afrobeat", padTimbre: "analog", beat: "afrobeats", bpm: 104),
        StudioScenePreset(id: "a_amap", genre: "afro", name: "Amapiano Log Drum & EP", va: "rhodesEp", vb: "subOctave", ka: 84, kb: 68, rev: 36, dly: 28, swell: 80, padMode: "afrobeat", padTimbre: "lofi", beat: "afrobeats", bpm: 112),
        StudioScenePreset(id: "a_latin", genre: "afro", name: "San Juan Tropical Keys", va: "pluckSynth", vb: "analogStrings", ka: 86, kb: 46, rev: 34, dly: 30, swell: 90, padMode: "afrobeat", padTimbre: "analog", beat: "reggaeton", bpm: 96),
        StudioScenePreset(id: "c_zimmer", genre: "cinematic", name: "Interstellar Organ & Sub", va: "warmOrgan", vb: "analogStrings", ka: 85, kb: 75, rev: 74, dly: 30, swell: 90, padMode: "cinematic", padTimbre: "cinema", beat: "cinematicWar", bpm: 90),
        StudioScenePreset(id: "c_cyber", genre: "cinematic", name: "Blade Runner CS-80 Brass", va: "brassSection", vb: "shimmerPad", ka: 82, kb: 66, rev: 70, dly: 45, swell: 84, padMode: "cinematic", padTimbre: "cyber", beat: "cinematicWar", bpm: 84),
        StudioScenePreset(id: "c_strings", genre: "cinematic", name: "Film Score Adagio Strings", va: "concertGrand", vb: "analogStrings", ka: 80, kb: 78, rev: 68, dly: 22, swell: 82, padMode: "cinematic", padTimbre: "cinema", beat: "cinematicWar", bpm: 72),
        StudioScenePreset(id: "r_funk", genre: "rock", name: "70s Superstition Clav", va: "clavinet", vb: "warmOrgan", ka: 90, kb: 45, rev: 26, dly: 18, swell: 94, padMode: "anthem1", padTimbre: "analog", beat: "popRock", bpm: 108),
        StudioScenePreset(id: "r_indie", genre: "rock", name: "Indie Pop Dream Piano", va: "concertGrand", vb: "shimmerPad", ka: 88, kb: 46, rev: 48, dly: 34, swell: 88, padMode: "anthem1", padTimbre: "sanctuary", beat: "popRock", bpm: 120),
        StudioScenePreset(id: "r_ballad", genre: "rock", name: "Acoustic Power Ballad", va: "concertGrand", vb: "analogStrings", ka: 92, kb: 50, rev: 44, dly: 24, swell: 90, padMode: "revival", padTimbre: "sanctuary", beat: "popRock", bpm: 78)
    ]

    static let beatPatterns: [BeatPatternPreset] = [
        BeatPatternPreset(id: "worshipAnthem", name: "Worship: Arena Tom & Kick Build", bpm: 74, swing: 5, kit: "acoustic", kick: [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0], perc: [0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 1, 1]),
        BeatPatternPreset(id: "gospelPocket", name: "Gospel / R&B: Neo-Soul Pocket", bpm: 84, swing: 28, kit: "acoustic", kick: [1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0], snare: [0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0], hat: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], perc: [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0]),
        BeatPatternPreset(id: "lofiChill", name: "Lo-Fi Hip-Hop: Dusty Boom-Bap", bpm: 78, swing: 34, kit: "lofi", kick: [1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1], perc: [0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]),
        BeatPatternPreset(id: "trap808", name: "Trap / Hip-Hop: 808 & Hi-Hat Rolls", bpm: 136, swing: 8, kit: "tr808", kick: [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0], snare: [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0], hat: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], perc: [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0]),
        BeatPatternPreset(id: "houseFour", name: "EDM / Deep House: Four-on-the-Floor", bpm: 124, swing: 10, kit: "tr909", kick: [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], hat: [0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0], perc: [0, 1, 0, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1]),
        BeatPatternPreset(id: "afrobeats", name: "Afrobeats: Lagos Syncopation", bpm: 104, swing: 18, kit: "tr808", kick: [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0], snare: [0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0], perc: [0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0]),
        BeatPatternPreset(id: "reggaeton", name: "Latin / Reggaeton: Dembow Pulse", bpm: 96, swing: 4, kit: "tr808", kick: [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], snare: [0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0], perc: [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0]),
        BeatPatternPreset(id: "popRock", name: "Pop / Rock: Stadium Drive", bpm: 118, swing: 0, kit: "acoustic", kick: [1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0], perc: [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
        BeatPatternPreset(id: "cinematicWar", name: "Cinematic: Epic War Toms", bpm: 90, swing: 0, kit: "acoustic", kick: [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 1, 1, 1], hat: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], perc: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 1]),
        BeatPatternPreset(id: "drumAndBass", name: "Drum & Bass: Fast Breakbeat", bpm: 172, swing: 0, kit: "tr909", kick: [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0], snare: [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], hat: [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0], perc: [0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0])
    ]

    static let catalog: [WorshipSong] = [
        WorshipSong(id: "en_01", category: .worshipEN, title: "Way Maker", artist: "Sinach / Leeland", originalKey: "E", bpm: 68, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A2", "E", "B", "C#m7"], lyricSnippet: "Way maker, miracle worker, promise keeper, light in the darkness...", fullSheet: nil),
        WorshipSong(id: "en_02", category: .worshipEN, title: "Goodness of God", artist: "Bethel Music / Jenn Johnson", originalKey: "Ab", bpm: 63, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Ab", "Db", "Ab/C", "Fm7", "Eb"], lyricSnippet: "All my life You have been faithful, all my life You have been so, so good...", fullSheet: nil),
        WorshipSong(id: "en_03", category: .worshipEN, title: "10,000 Reasons (Bless the Lord)", artist: "Matt Redman", originalKey: "G", bpm: 73, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "G", "D/F#", "Em7"], lyricSnippet: "Bless the Lord, O my soul, O my soul, worship His holy name...", fullSheet: nil),
        WorshipSong(id: "en_04", category: .worshipEN, title: "Oceans (Where Feet May Fail)", artist: "Hillsong UNITED", originalKey: "D", bpm: 66, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["Bm7", "A/C#", "D", "A", "G"], lyricSnippet: "Spirit lead me where my trust is without borders...", fullSheet: nil),
        WorshipSong(id: "en_05", category: .worshipEN, title: "What A Beautiful Name", artist: "Hillsong Worship", originalKey: "D", bpm: 68, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "G", "Bm7", "A"], lyricSnippet: "What a beautiful Name it is, nothing compares to this...", fullSheet: nil),
        WorshipSong(id: "en_06", category: .worshipEN, title: "Build My Life", artist: "Pat Barrett / Housefires", originalKey: "G", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "C2", "G/B", "Em7", "D"], lyricSnippet: "Holy, there is no one like You, there is none beside You...", fullSheet: nil),
        WorshipSong(id: "en_07", category: .worshipEN, title: "The Blessing", artist: "Kari Jobe & Elevation Worship", originalKey: "B", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "E", "B/D#", "F#", "G#m7"], lyricSnippet: "The Lord bless you and keep you, make His face shine upon you...", fullSheet: nil),
        WorshipSong(id: "en_08", category: .worshipEN, title: "Living Hope", artist: "Phil Wickham", originalKey: "Eb", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Eb", "Bb/D", "Ab/C", "Bb", "Cm7"], lyricSnippet: "Hallelujah, praise the One who set me free...", fullSheet: nil),
        WorshipSong(id: "en_09", category: .worshipEN, title: "Gratitude", artist: "Brandon Lake", originalKey: "B", bpm: 78, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "G#m7", "F#", "E"], lyricSnippet: "So I throw up my hands and praise You again and again...", fullSheet: nil),
        WorshipSong(id: "en_10", category: .worshipEN, title: "Holy Forever", artist: "Chris Tomlin", originalKey: "Db", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Db", "Gb2", "Bbm7", "Ab"], lyricSnippet: "A thousand generations falling down in worship to sing the song of ages...", fullSheet: nil),
        WorshipSong(id: "en_11", category: .worshipEN, title: "How Great Is Our God", artist: "Chris Tomlin", originalKey: "C", bpm: 78, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "Am7", "F2", "G"], lyricSnippet: "How great is our God, sing with me how great is our God...", fullSheet: nil),
        WorshipSong(id: "en_12", category: .worshipEN, title: "Cornerstone", artist: "Hillsong Worship", originalKey: "C", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "Am", "F", "G"], lyricSnippet: "Christ alone, Cornerstone, weak made strong in the Savior's love...", fullSheet: nil),
        WorshipSong(id: "en_13", category: .worshipEN, title: "In Christ Alone", artist: "Keith & Kristyn Getty", originalKey: "Eb", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Ab", "Eb", "Bb", "Cm7"], lyricSnippet: "In Christ alone my hope is found, He is my light, my strength, my song...", fullSheet: nil),
        WorshipSong(id: "en_14", category: .worshipEN, title: "Here I Am To Worship", artist: "Tim Hughes", originalKey: "E", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["E", "B", "F#m7", "A2"], lyricSnippet: "Here I am to worship, here I am to bow down...", fullSheet: nil),
        WorshipSong(id: "en_15", category: .worshipEN, title: "Above All", artist: "Michael W. Smith / Lenny LeBlanc", originalKey: "A", bpm: 65, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["A", "D/A", "E/A", "F#m7"], lyricSnippet: "Above all powers, above all kings, above all nature and all created things...", fullSheet: nil),
        WorshipSong(id: "en_16", category: .worshipEN, title: "Shout to the Lord", artist: "Darlene Zschech", originalKey: "A", bpm: 74, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "F#m", "D", "E"], lyricSnippet: "My Jesus, my Savior, Lord there is none like You...", fullSheet: nil),
        WorshipSong(id: "en_17", category: .worshipEN, title: "Open The Eyes Of My Heart", artist: "Paul Baloche", originalKey: "E", bpm: 112, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B/D#", "A2", "E"], lyricSnippet: "Open the eyes of my heart Lord, I want to see You...", fullSheet: nil),
        WorshipSong(id: "en_18", category: .worshipEN, title: "Heart of Worship", artist: "Matt Redman", originalKey: "D", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "A/C#", "Em7", "A"], lyricSnippet: "I'm coming back to the heart of worship, and it's all about You...", fullSheet: nil),
        WorshipSong(id: "en_19", category: .worshipEN, title: "Amazing Grace (My Chains Are Gone)", artist: "Chris Tomlin", originalKey: "F", bpm: 66, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "Bb/F", "C/E", "Dm7"], lyricSnippet: "My chains are gone, I've been set free, my God my Savior has ransomed me...", fullSheet: nil),
        WorshipSong(id: "en_20", category: .worshipEN, title: "Reckless Love", artist: "Cory Asbury", originalKey: "Gb", bpm: 83, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["Ebm7", "Db", "Cb2", "Gb"], lyricSnippet: "Oh, the overwhelming, never-ending, reckless love of God...", fullSheet: nil),
        WorshipSong(id: "en_21", category: .worshipEN, title: "King of Kings", artist: "Hillsong Worship", originalKey: "D", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D/F#", "G", "A", "Bm7"], lyricSnippet: "Praise the Father, praise the Son, praise the Spirit Three in One...", fullSheet: nil),
        WorshipSong(id: "en_22", category: .worshipEN, title: "Good Good Father", artist: "Chris Tomlin / Housefires", originalKey: "A", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "You're a good, good Father, it's who You are...", fullSheet: nil),
        WorshipSong(id: "en_23", category: .worshipEN, title: "This I Believe (The Creed)", artist: "Hillsong Worship", originalKey: "C", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["F", "Am", "G", "C/E"], lyricSnippet: "I believe in God our Father, I believe in Christ the Son...", fullSheet: nil),
        WorshipSong(id: "en_24", category: .worshipEN, title: "Great Are You Lord", artist: "All Sons & Daughters", originalKey: "A", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D2", "F#m7", "E"], lyricSnippet: "It's Your breath in our lungs, so we pour out our praise...", fullSheet: nil),
        WorshipSong(id: "en_25", category: .worshipEN, title: "Graves Into Gardens", artist: "Elevation Worship", originalKey: "B", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "E", "G#m7", "F#"], lyricSnippet: "You turn mourning to dancing, You give beauty for ashes...", fullSheet: nil),
        WorshipSong(id: "en_26", category: .worshipEN, title: "Raise A Hallelujah", artist: "Bethel Music", originalKey: "Db", bpm: 82, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Db", "Gb", "Bbm7", "Ab"], lyricSnippet: "I raise a hallelujah in the presence of my enemies...", fullSheet: nil),
        WorshipSong(id: "en_27", category: .worshipEN, title: "Who You Say I Am", artist: "Hillsong Worship", originalKey: "Gb", bpm: 86, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Gb", "Ebm7", "Db", "Cb2"], lyricSnippet: "Who the Son sets free, oh is free indeed, I'm a child of God...", fullSheet: nil),
        WorshipSong(id: "en_28", category: .worshipEN, title: "No Longer Slaves", artist: "Bethel Music / Jonathan Helser", originalKey: "Bb", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb", "Gm7", "F"], lyricSnippet: "I'm no longer a slave to fear, I am a child of God...", fullSheet: nil),
        WorshipSong(id: "en_29", category: .worshipEN, title: "Do It Again", artist: "Elevation Worship", originalKey: "Bb", bpm: 86, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Eb2", "Bb/D", "Gm7", "F"], lyricSnippet: "Your promise still stands, great is Your faithfulness...", fullSheet: nil),
        WorshipSong(id: "en_30", category: .worshipEN, title: "O Praise The Name (Anástasis)", artist: "Hillsong Worship", originalKey: "C", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "F", "Am", "G"], lyricSnippet: "O praise the Name of the Lord our God, O praise His Name forevermore...", fullSheet: nil),
        WorshipSong(id: "en_31", category: .worshipEN, title: "Mighty To Save", artist: "Hillsong Worship", originalKey: "A", bpm: 75, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A", "F#m", "E"], lyricSnippet: "Savior, He can move the mountains, my God is mighty to save...", fullSheet: nil),
        WorshipSong(id: "en_32", category: .worshipEN, title: "Everlasting God", artist: "Brenton Brown", originalKey: "Bb", bpm: 112, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Bb/D", "Eb", "Gm7", "F"], lyricSnippet: "Strength will rise as we wait upon the Lord...", fullSheet: nil),
        WorshipSong(id: "en_33", category: .worshipEN, title: "Forever (We Sing Hallelujah)", artist: "Kari Jobe", originalKey: "G", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D", "Em7", "C2"], lyricSnippet: "Forever He is glorified, forever He is lifted high...", fullSheet: nil),
        WorshipSong(id: "en_34", category: .worshipEN, title: "Jesus Messiah", artist: "Chris Tomlin", originalKey: "B", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "C#m7", "B/D#", "E2", "F#"], lyricSnippet: "Jesus Messiah, Name above all names, Blessed Redeemer...", fullSheet: nil),
        WorshipSong(id: "en_35", category: .worshipEN, title: "Lord I Need You", artist: "Matt Maher", originalKey: "B", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["B", "E2", "G#m7", "F#"], lyricSnippet: "Lord, I need You, oh I need You, every hour I need You...", fullSheet: nil),
        WorshipSong(id: "en_36", category: .worshipEN, title: "I Surrender", artist: "Hillsong Worship", originalKey: "F", bpm: 76, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["Dm", "F", "C", "Bb"], lyricSnippet: "I surrender, I surrender, I want to know You more...", fullSheet: nil),
        WorshipSong(id: "en_37", category: .worshipEN, title: "Hosanna (Praise Is Rising)", artist: "Paul Baloche", originalKey: "G", bpm: 112, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "C2", "Em7", "D"], lyricSnippet: "Hosanna, hosanna, You are the God who saves us...", fullSheet: nil),
        WorshipSong(id: "en_38", category: .worshipEN, title: "Hosanna (I See The King of Glory)", artist: "Hillsong UNITED", originalKey: "E", bpm: 75, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["C#m7", "E", "F#m7", "G#m7"], lyricSnippet: "Hosanna, hosanna, hosanna in the highest...", fullSheet: nil),
        WorshipSong(id: "en_39", category: .worshipEN, title: "Our God", artist: "Chris Tomlin", originalKey: "B", bpm: 105, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G#m", "E", "B", "F#"], lyricSnippet: "Our God is greater, our God is stronger, God You are higher than any other...", fullSheet: nil),
        WorshipSong(id: "en_40", category: .worshipEN, title: "This Is Amazing Grace", artist: "Phil Wickham", originalKey: "Bb", bpm: 98, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb", "Gm7", "F"], lyricSnippet: "This is amazing grace, this is unfailing love...", fullSheet: nil),
        WorshipSong(id: "en_41", category: .worshipEN, title: "Firm Foundation (He Won't)", artist: "Cody Carnes / Maverick City", originalKey: "Bb", bpm: 75, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Gm7", "Eb2", "F"], lyricSnippet: "Christ is my firm foundation, the rock on which I stand...", fullSheet: nil),
        WorshipSong(id: "en_42", category: .worshipEN, title: "I Speak Jesus", artist: "Charity Gayle", originalKey: "E", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "C#m7", "B", "A2"], lyricSnippet: "I just wanna speak the Name of Jesus over every heart and every mind...", fullSheet: nil),
        WorshipSong(id: "en_43", category: .worshipEN, title: "Trust In God", artist: "Elevation Worship", originalKey: "Ab", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Ab", "Fm7", "Db2", "Eb"], lyricSnippet: "I sought the Lord and He heard and He answered...", fullSheet: nil),
        WorshipSong(id: "en_44", category: .worshipEN, title: "Worthy Of It All", artist: "David Brymer / CeCe Winans", originalKey: "A", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D2", "E", "A/C#", "F#m7"], lyricSnippet: "You are worthy of it all, for from You are all things...", fullSheet: nil),
        WorshipSong(id: "en_45", category: .worshipEN, title: "We Fall Down", artist: "Chris Tomlin", originalKey: "E", bpm: 66, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["E", "B/D#", "C#m7", "A2", "B"], lyricSnippet: "We fall down, we lay our crowns at the feet of Jesus...", fullSheet: nil),
        WorshipSong(id: "en_46", category: .worshipEN, title: "Jireh", artist: "Elevation Worship & Maverick City", originalKey: "Eb", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Ab2", "Eb/G", "Fm7", "Eb", "Bb"], lyricSnippet: "Jireh, You are enough — I will be content in every circumstance...", fullSheet: nil),
        WorshipSong(id: "en_47", category: .worshipEN, title: "Same God", artist: "Elevation Worship", originalKey: "Db", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Db", "Gb2", "Bbm7", "Ab"], lyricSnippet: "I'm calling on the God of Jacob, whose love endures through generations...", fullSheet: nil),
        WorshipSong(id: "en_48", category: .worshipEN, title: "Praise", artist: "Elevation Worship", originalKey: "A", bpm: 127, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "Let everything that has breath praise the Lord...", fullSheet: nil),
        WorshipSong(id: "en_49", category: .worshipEN, title: "Battle Belongs", artist: "Phil Wickham", originalKey: "Db", bpm: 81, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Db", "Gb2", "Bbm7", "Ab"], lyricSnippet: "When all I see is the battle, You see my victory...", fullSheet: nil),
        WorshipSong(id: "en_50", category: .worshipEN, title: "House Of The Lord", artist: "Phil Wickham", originalKey: "Bb", bpm: 86, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb2", "Gm7", "F"], lyricSnippet: "There is joy in the house of the Lord today...", fullSheet: nil),
        WorshipSong(id: "en_51", category: .worshipEN, title: "Promises", artist: "Maverick City Music", originalKey: "Bb", bpm: 85, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb2", "Gm7", "F"], lyricSnippet: "Great is Your faithfulness to me, from the rising sun to the setting same...", fullSheet: nil),
        WorshipSong(id: "en_52", category: .worshipEN, title: "Thank You Jesus For The Blood", artist: "Charity Gayle", originalKey: "C", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "F/C", "Am7", "G"], lyricSnippet: "Thank You Jesus for the blood applied, You have washed me white...", fullSheet: nil),
        WorshipSong(id: "en_53", category: .worshipEN, title: "Yet Not I But Through Christ In Me", artist: "CityAlight", originalKey: "C", bpm: 75, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "F", "Am", "G"], lyricSnippet: "To this I hold, my hope is only Jesus, all the glory evermore to Him...", fullSheet: nil),
        WorshipSong(id: "en_54", category: .worshipEN, title: "King Of My Heart", artist: "Bethel Music / John Mark McMillan", originalKey: "A", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "Let the King of my heart be the mountain where I run...", fullSheet: nil),
        WorshipSong(id: "en_55", category: .worshipEN, title: "O Come To The Altar", artist: "Elevation Worship", originalKey: "B", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "E2", "G#m7", "F#"], lyricSnippet: "O come to the altar, the Father's arms are open wide...", fullSheet: nil),
        WorshipSong(id: "en_56", category: .worshipEN, title: "Lion And The Lamb", artist: "Leeland / Bethel Music", originalKey: "B", bpm: 90, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "C#m7", "E2", "G#m7", "F#"], lyricSnippet: "Our God is the Lion, the Lion of Judah, He's roaring with power...", fullSheet: nil),
        WorshipSong(id: "en_57", category: .worshipEN, title: "Tremble", artist: "Mosaic MSC", originalKey: "E", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["C#m7", "A2", "E", "B"], lyricSnippet: "Jesus, Jesus, You make the darkness tremble...", fullSheet: nil),
        WorshipSong(id: "en_58", category: .worshipEN, title: "Christ Be Magnified", artist: "Cody Carnes", originalKey: "A", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "O Christ be magnified, let His praise arise...", fullSheet: nil),
        WorshipSong(id: "en_59", category: .worshipEN, title: "Champion", artist: "Bethel Music / Dante Bowe", originalKey: "Bb", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Eb2", "Bb", "Gm7", "F"], lyricSnippet: "You are my Champion, giants fall when You stand...", fullSheet: nil),
        WorshipSong(id: "en_60", category: .worshipEN, title: "Great Things", artist: "Phil Wickham", originalKey: "B", bpm: 102, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["B", "E2", "G#m7", "F#"], lyricSnippet: "O Hero of Heaven, You conquered the grave, You free every captive...", fullSheet: nil),
        WorshipSong(id: "en_61", category: .worshipEN, title: "Honey In The Rock", artist: "Brooke Ligertwood & Brandon Lake", originalKey: "D", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "G2", "Bm7", "A"], lyricSnippet: "Oh, how sweet, how sweet it is to trust in You Jesus...", fullSheet: nil),
        WorshipSong(id: "en_62", category: .worshipEN, title: "Forever Reign", artist: "Hillsong Worship", originalKey: "C", bpm: 82, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G", "Am7", "F2"], lyricSnippet: "Oh, I'm running to Your arms, the riches of Your love will always be enough...", fullSheet: nil),
        WorshipSong(id: "en_63", category: .worshipEN, title: "Broken Vessels (Amazing Grace)", artist: "Hillsong Worship", originalKey: "G", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["Em7", "G", "C2", "D"], lyricSnippet: "Amazing grace, how sweet the sound, I can see the love in Your eyes...", fullSheet: nil),
        WorshipSong(id: "en_64", category: .worshipEN, title: "So Will I (100 Billion X)", artist: "Hillsong UNITED", originalKey: "C", bpm: 64, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Am7", "F2", "C", "G"], lyricSnippet: "If the stars were made to worship so will I...", fullSheet: nil),
        WorshipSong(id: "en_65", category: .worshipEN, title: "Lead Me To The Cross", artist: "Hillsong UNITED", originalKey: "D", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "revival", padTimbre: "sanctuary", chords: ["Bm7", "A", "G2", "D"], lyricSnippet: "Lead me to the cross where Your love poured out...", fullSheet: nil),
        WorshipSong(id: "tl_01", category: .worshipTL, title: "Sukdulang Biyaya", artist: "Musikatha", originalKey: "G", bpm: 68, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D/F#", "Em7", "C2", "Am7", "D"], lyricSnippet: "Habang buhay papupurihan Ka, habang buhay maglilingkod Sa'yo...", fullSheet: nil),
        WorshipSong(id: "tl_02", category: .worshipTL, title: "Tapat Kailanman", artist: "Musikatha", originalKey: "F", bpm: 66, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "C/E", "Dm7", "Bb2", "Gm7", "C"], lyricSnippet: "Sa pangalan ni Hesus may kagalingan, may kaligtasan...", fullSheet: nil),
        WorshipSong(id: "tl_03", category: .worshipTL, title: "Walang Hanggang Sasambahin", artist: "Faithmusic Manila", originalKey: "A", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "E/G#", "F#m7", "D2", "Bm7", "E"], lyricSnippet: "Nais kong Ika'y maranasan, pagkilos Mo'y aking inaasam...", fullSheet: nil),
        WorshipSong(id: "tl_04", category: .worshipTL, title: "Kalakip ng Awitin", artist: "Musikatha", originalKey: "D", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A/C#", "Bm7", "G2", "Em7", "A"], lyricSnippet: "Kung mayroon lamang akong isang libong buhay, hindi ipagkakait...", fullSheet: nil),
        WorshipSong(id: "tl_05", category: .worshipTL, title: "Banal Mong Tahanan", artist: "Musikatha", originalKey: "C", bpm: 65, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "G/B", "Am7", "F2", "Dm7", "G"], lyricSnippet: "Ang puso ko'y dinudulog Sa'yo, nagpapakumbaba, nagsusumamo...", fullSheet: nil),
        WorshipSong(id: "tl_06", category: .worshipTL, title: "Ikaw Ang Lahat Sa Akin", artist: "Ella May Saison / Worship", originalKey: "Eb", bpm: 64, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Eb", "Bb/D", "Cm7", "Ab2", "Fm7", "Bb"], lyricSnippet: "Ikaw ang lahat sa akin, kahit ika'y wala sa aking piling...", fullSheet: nil),
        WorshipSong(id: "tl_07", category: .worshipTL, title: "Hesus", artist: "Aegis / Freddie Aguilar Worship", originalKey: "Am", bpm: 68, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "revival", padTimbre: "sanctuary", chords: ["Am", "Dm", "G", "C", "E7"], lyricSnippet: "Kung nag-iisa at nalulumbay dahil sa hirap mong tinataglay...", fullSheet: nil),
        WorshipSong(id: "tl_08", category: .worshipTL, title: "Pupurihin Ka Sa Awit", artist: "Musikatha", originalKey: "E", bpm: 76, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B/D#", "C#m7", "A2", "F#m7", "B"], lyricSnippet: "Walang hanggang katapatan sa buhay ko'y lagi Mong laan...", fullSheet: nil),
        WorshipSong(id: "tl_09", category: .worshipTL, title: "Kay Buti-Buti Mo Panginoon", artist: "Luis Baldomaro", originalKey: "G", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "Bm7", "C2", "Am7", "D"], lyricSnippet: "Kay buti-buti Mo Panginoon, sa lahat ng oras, sa bawat araw...", fullSheet: nil),
        WorshipSong(id: "tl_10", category: .worshipTL, title: "Dakilang Katapatan", artist: "Papuri Singers", originalKey: "D", bpm: 66, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "F#m7", "G2", "Em7", "A"], lyricSnippet: "Sadyang kay buti ng ating Panginoon, magtatapat sa habang panahon...", fullSheet: nil),
        WorshipSong(id: "tl_11", category: .worshipTL, title: "Salamat Panginoon", artist: "Musikatha", originalKey: "G", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "D/F#", "Em7", "C2", "D"], lyricSnippet: "Ikaw ay mabuti bawat sandali, sa habang buhay ay mananatili...", fullSheet: nil),
        WorshipSong(id: "tl_12", category: .worshipTL, title: "Puso Ko'y Iyong Sinisiyasat", artist: "Musikatha", originalKey: "F", bpm: 64, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "C/E", "Dm7", "Bb2", "C"], lyricSnippet: "Puso ko'y Iyong sinisiyasat, buhay ko'y Iyong alam...", fullSheet: nil),
        WorshipSong(id: "tl_13", category: .worshipTL, title: "Ang Tanging Alay Ko", artist: "Papuri Singers", originalKey: "C", bpm: 68, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Dm7", "G", "C", "Am7", "F"], lyricSnippet: "Salamat sa Iyo aking Panginoong Hesus, ako'y inibig Mo...", fullSheet: nil),
        WorshipSong(id: "tl_14", category: .worshipTL, title: "Di Ka Nagkulang", artist: "Musikatha", originalKey: "A", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "E/G#", "F#m7", "D2", "E"], lyricSnippet: "Ikaw lang ang pag-asa ko, tanging Ikaw ang buhay ko Hesus...", fullSheet: nil),
        WorshipSong(id: "tl_15", category: .worshipTL, title: "Sabik Sa Presensya Mo", artist: "Faithmusic Manila", originalKey: "G", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "C2", "Em7", "D"], lyricSnippet: "Ako ay narito ngayon naghihintay, inaasam-asam presensya Mo'y muling maranasan...", fullSheet: nil),
        WorshipSong(id: "tl_16", category: .worshipTL, title: "Mahal Na Mahal Kita Panginoon", artist: "Rommel Guevara", originalKey: "E", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["E", "A2", "F#m7", "B"], lyricSnippet: "Mahal na mahal kita Panginoon, kailanma'y di kita ipagpapalit...", fullSheet: nil),
        WorshipSong(id: "tl_17", category: .worshipTL, title: "Napakabuti Mo", artist: "Rommel Guevara", originalKey: "D", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A/C#", "Bm7", "G2", "A"], lyricSnippet: "Napakabuti Mo, hindi Ka nagbabago, noon, ngayon, kailanman...", fullSheet: nil),
        WorshipSong(id: "tl_18", category: .worshipTL, title: "Ikaw Ang Tunay Na Diyos", artist: "Rommel Guevara", originalKey: "G", bpm: 76, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "Em7", "C2", "D"], lyricSnippet: "Pupurihin Ka O Diyos, ang aming alay ay pagsamba...", fullSheet: nil),
        WorshipSong(id: "tl_19", category: .worshipTL, title: "Hesus Tunay Kang Tapat", artist: "Faithmusic Manila", originalKey: "C", bpm: 70, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G/B", "Am7", "F2", "G"], lyricSnippet: "Hesus tunay Kang tapat, sa buhay ko'y sapat...", fullSheet: nil),
        WorshipSong(id: "tl_20", category: .worshipTL, title: "Tanging Pagmamahal", artist: "Musikatha", originalKey: "Bb", bpm: 66, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Bb", "F/A", "Gm7", "Eb2", "F"], lyricSnippet: "Walang ibang nagmahal sa akin ng katulad Mo...", fullSheet: nil),
        WorshipSong(id: "tl_21", category: .worshipTL, title: "Gabay", artist: "Musikatha", originalKey: "A", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["A", "D2", "Bm7", "E"], lyricSnippet: "Ikaw ang gabay sa bawat hakbang ng buhay ko...", fullSheet: nil),
        WorshipSong(id: "tl_22", category: .worshipTL, title: "Karapat-Dapat Ka", artist: "Faithmusic Manila", originalKey: "E", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B", "C#m7", "A2"], lyricSnippet: "Karapat-dapat Ka sa aming papuri at pagsamba...", fullSheet: nil),
        WorshipSong(id: "tl_23", category: .worshipTL, title: "Wala Kang Katulad", artist: "Musikatha", originalKey: "D", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "G2", "Bm7", "A"], lyricSnippet: "Awitin ko man lahat ng awit sa mundo, di kayang ilarawan kadakilaan Mo...", fullSheet: nil),
        WorshipSong(id: "tl_24", category: .worshipTL, title: "Pinagpala", artist: "Faithmusic Manila", originalKey: "G", bpm: 78, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D", "Em7", "C2"], lyricSnippet: "Pinagpala ang buhay ko dahil Sa'yo Panginoon...", fullSheet: nil),
        WorshipSong(id: "tl_25", category: .worshipTL, title: "Higit Sa Lahat", artist: "Musikatha", originalKey: "F", bpm: 70, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["F", "Bb2", "Dm7", "C"], lyricSnippet: "Higit sa lahat ng bagay dito sa mundo, Ikaw ang kailangan ko...", fullSheet: nil),
        WorshipSong(id: "tl_26", category: .worshipTL, title: "Malaya", artist: "Musikatha", originalKey: "C", bpm: 82, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G", "Am7", "F2"], lyricSnippet: "Malaya na ako sa kasalanan, pinalaya Mo ako Hesus...", fullSheet: nil),
        WorshipSong(id: "tl_27", category: .worshipTL, title: "Sa Piling Mo", artist: "Rommel Guevara", originalKey: "G", bpm: 66, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "C2", "Am7", "D"], lyricSnippet: "Sa piling Mo ay may kapayapaan, sa piling Mo ay may kagalakan...", fullSheet: nil),
        WorshipSong(id: "tl_28", category: .worshipTL, title: "Panginoon Kay Buti Mo", artist: "Faithmusic Manila", originalKey: "A", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "Panginoon kay buti Mo sa akin, Ikaw lamang ang tangi kong sasambahin...", fullSheet: nil),
        WorshipSong(id: "tl_29", category: .worshipTL, title: "Sumasamba Sa'yo", artist: "Musikatha", originalKey: "E", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["E", "A2", "C#m7", "B"], lyricSnippet: "Sumasamba Sa'yo, nagpupuri Sa'yo, itinataas ang ngalan Mo...", fullSheet: nil),
        WorshipSong(id: "tl_30", category: .worshipTL, title: "Biyaya Mo'y Sapat", artist: "OPM Worship", originalKey: "D", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A/C#", "Bm7", "G2", "A"], lyricSnippet: "Sa bawat pagsubok biyaya Mo'y sapat sa akin...", fullSheet: nil),
        WorshipSong(id: "tl_31", category: .worshipTL, title: "Lagi Kang Tapat", artist: "Victory Worship", originalKey: "G", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D/F#", "Em7", "C2"], lyricSnippet: "Lagi Kang tapat, kailanma'y di nagbabago ang pag-ibig Mo...", fullSheet: nil),
        WorshipSong(id: "tl_32", category: .worshipTL, title: "Lilim (In Your Shelter)", artist: "Victory Worship", originalKey: "Eb", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Eb", "Bb/D", "Cm7", "Ab2"], lyricSnippet: "Sa lilim ng Iyong mga pakpak, ako ay ligtas at payapa...", fullSheet: nil),
        WorshipSong(id: "tl_33", category: .worshipTL, title: "Sama-Sama", artist: "Victory Worship", originalKey: "A", bpm: 118, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "Sama-sama nating purihin ang ngalan ng ating Panginoon...", fullSheet: nil),
        WorshipSong(id: "tl_34", category: .worshipTL, title: "Safe (Tagalog / Bilingual)", artist: "Victory Worship", originalKey: "E", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B/D#", "C#m7", "A2"], lyricSnippet: "Under Your wings I am covered and safe in Your love...", fullSheet: nil),
        WorshipSong(id: "tl_35", category: .worshipTL, title: "Tribes (Bawat Lahi)", artist: "Victory Worship", originalKey: "C", bpm: 116, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G", "Am7", "F2"], lyricSnippet: "Bawat lahi, bawat wika ay magpupuri sa Iyo...", fullSheet: nil),
        WorshipSong(id: "tl_36", category: .worshipTL, title: "Ikaw Ang Hari", artist: "Victory Worship", originalKey: "D", bpm: 76, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A/C#", "Bm7", "G2"], lyricSnippet: "Ikaw ang Hari ng aking buhay, itinataas Ka magpakailanman...", fullSheet: nil),
        WorshipSong(id: "tl_37", category: .worshipTL, title: "Walang Imposible Sa'yo", artist: "Faithmusic Manila", originalKey: "G", bpm: 78, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "C2", "Em7", "D"], lyricSnippet: "Walang imposible sa ating Diyos, kaya Niyang gawin ang lahat...", fullSheet: nil),
        WorshipSong(id: "tl_38", category: .worshipTL, title: "Kamangha-Mangha", artist: "Faithmusic Manila", originalKey: "A", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "E/G#", "F#m7", "D2"], lyricSnippet: "Kamangha-mangha ang Iyong mga gawa, O Diyos na makapangyarihan...", fullSheet: nil),
        WorshipSong(id: "tl_39", category: .worshipTL, title: "Aawit, Sasayaw", artist: "Faithmusic Manila", originalKey: "E", bpm: 122, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "A2", "C#m7", "B"], lyricSnippet: "Aawit, sasayaw, magpupuri sa Iyo nang buong galak...", fullSheet: nil),
        WorshipSong(id: "tl_40", category: .worshipTL, title: "Buhay Ko'y Sa'yo", artist: "Musikatha", originalKey: "C", bpm: 68, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "G/B", "Am7", "F2", "G"], lyricSnippet: "Buhay ko'y alay Sa'yo Panginoon, gamitin Mo ayon sa kalooban Mo...", fullSheet: nil),
        WorshipSong(id: "tl_41", category: .worshipTL, title: "Kabanal-Banalan", artist: "Musikatha", originalKey: "D", bpm: 66, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "F#m7", "G2", "Em7", "A"], lyricSnippet: "Kabanal-banalan Ka O Diyos, karapat-dapat sa aming pagsamba...", fullSheet: nil),
        WorshipSong(id: "tl_42", category: .worshipTL, title: "Sa'yo Lamang", artist: "Bukaspalad / Worship Classic", originalKey: "F", bpm: 64, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "Bb/F", "C/E", "Dm7", "Gm7", "C"], lyricSnippet: "Puso ko'y binihag Mo sa tamis ng pagsuyo, tanggapin yaring alay...", fullSheet: nil),
        WorshipSong(id: "tl_43", category: .worshipTL, title: "Tanging Yaman", artist: "Bukaspalad / Worship Classic", originalKey: "C", bpm: 66, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "F/C", "G/B", "Am7", "Dm7", "G"], lyricSnippet: "Ikaw ang aking tanging yaman na di lubusang masumpungan...", fullSheet: nil),
        WorshipSong(id: "tl_44", category: .worshipTL, title: "Lead Me Lord (OPM Classic)", artist: "Gary Valenciano", originalKey: "G", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "Bm7", "C2", "Am7", "D"], lyricSnippet: "Lead me Lord, lead me by the hand and make me face the rising sun...", fullSheet: nil),
        WorshipSong(id: "tl_45", category: .worshipTL, title: "Di Mo Ako Pababayaan", artist: "Rommel Guevara", originalKey: "G", bpm: 70, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D/F#", "Em7", "C2", "D"], lyricSnippet: "Di Mo ako pababayaan, sa bawat araw ay Iyong iingatan...", fullSheet: nil),
        WorshipSong(id: "tl_46", category: .worshipTL, title: "Ikaw Ang Aking Diyos", artist: "Rommel Guevara", originalKey: "E", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B", "C#m7", "A2"], lyricSnippet: "Ikaw ang aking Diyos, ang aking tagapagligtas at kalakasan...", fullSheet: nil),
        WorshipSong(id: "tl_47", category: .worshipTL, title: "Ikaw Ang Kalakasan", artist: "Musikatha", originalKey: "D", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "G2", "Bm7", "A"], lyricSnippet: "Ikaw ang kalakasan ko sa oras ng kahinaan...", fullSheet: nil),
        WorshipSong(id: "tl_48", category: .worshipTL, title: "Sapat Na At Higit Pa", artist: "Musikatha", originalKey: "A", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "F#m7", "E"], lyricSnippet: "Sapat na at higit pa ang Iyong biyaya sa buhay ko...", fullSheet: nil),
        WorshipSong(id: "tl_49", category: .worshipTL, title: "Kaluwalhatian", artist: "Musikatha", originalKey: "E", bpm: 68, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "A2", "C#m7", "B"], lyricSnippet: "Kaluwalhatian at karangalan ay para lamang Sa'yo Hesus...", fullSheet: nil),
        WorshipSong(id: "tl_50", category: .worshipTL, title: "Pagsamo", artist: "Musikatha", originalKey: "C", bpm: 64, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "Am7", "F2", "Dm7", "G"], lyricSnippet: "Dinggin Mo ang aking pagsamo O Panginoon ng habag...", fullSheet: nil),
        WorshipSong(id: "tl_51", category: .worshipTL, title: "Tanging Ikaw", artist: "Malayang Pilipino", originalKey: "G", bpm: 72, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "Em7", "C2", "D"], lyricSnippet: "Tanging Ikaw lamang ang pupurihin at sasambahin magpakailanman...", fullSheet: nil),
        WorshipSong(id: "tl_52", category: .worshipTL, title: "Sumigaw Sa Galak", artist: "Malayang Pilipino", originalKey: "A", bpm: 120, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "D2", "E", "F#m7"], lyricSnippet: "Sumigaw sa galak ang lahat ng nilalang, purihin ang Panginoon...", fullSheet: nil),
        WorshipSong(id: "tl_53", category: .worshipTL, title: "Maghari Ka", artist: "Jesus One Generation", originalKey: "D", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A/C#", "Bm7", "G2"], lyricSnippet: "Maghari Ka sa buhay ko, maghari Ka sa bansang ito...", fullSheet: nil),
        WorshipSong(id: "tl_54", category: .worshipTL, title: "Mananatili", artist: "Jesus One Generation", originalKey: "G", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "C2", "Em7", "D"], lyricSnippet: "Mananatili sa Iyong presensya, mananatili sa Iyong pag-ibig...", fullSheet: nil),
        WorshipSong(id: "tl_55", category: .worshipTL, title: "Kasama Natin Ang Diyos", artist: "Musikatha", originalKey: "E", bpm: 116, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["E", "B", "C#m7", "A2"], lyricSnippet: "Kasama natin ang Diyos, di ako mangangamba, di ako matatakot...", fullSheet: nil),
        WorshipSong(id: "tl_56", category: .worshipTL, title: "Bawat Araw", artist: "Faithmusic Manila", originalKey: "C", bpm: 76, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G", "Am7", "F2"], lyricSnippet: "Bawat araw ay bagong biyaya, bawat umaga ay bagong pag-asa...", fullSheet: nil),
        WorshipSong(id: "tl_57", category: .worshipTL, title: "Tunay Kang Dakila", artist: "Papuri Singers", originalKey: "Bb", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb2", "Gm7", "F"], lyricSnippet: "Tunay Kang dakila, tunay Kang mabuti sa lahat ng panahon...", fullSheet: nil),
        WorshipSong(id: "tl_58", category: .worshipTL, title: "Pupurihin Kita", artist: "Rommel Guevara", originalKey: "F", bpm: 74, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["F", "Bb2", "Dm7", "C"], lyricSnippet: "Pupurihin Kita ng buong puso ko, ihahayag ko ang kabutihan Mo...", fullSheet: nil),
        WorshipSong(id: "tl_59", category: .worshipTL, title: "Panginoon Ikaw Ang Buhay Ko", artist: "OPM Worship", originalKey: "D", bpm: 68, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "G2", "Em7", "A"], lyricSnippet: "Panginoon Ikaw ang buhay ko, ang pag-asa at sandigan ko...", fullSheet: nil),
        WorshipSong(id: "tl_60", category: .worshipTL, title: "Walang Hanggan", artist: "OPM Worship", originalKey: "A", bpm: 70, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["A", "E/G#", "F#m7", "D2"], lyricSnippet: "Walang hanggang pag-ibig Mo ang nagbibigay buhay sa akin...", fullSheet: nil),
        WorshipSong(id: "hy_01", category: .hymns, title: "Amazing Grace", artist: "John Newton (1779)", originalKey: "G", bpm: 64, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "G7", "C", "G", "Em", "D"], lyricSnippet: "Amazing grace! How sweet the sound that saved a wretch like me...", fullSheet: "[VERSE 1]\nG                 C         G\nAmazing grace! How sweet the sound\nG                 Em      D\nThat saved a wretch like me!\nG         G7       C        G\nI once was lost, but now am found,\nEm        D        G\nWas blind, but now I see.\n\n[VERSE 2]\nG                    C        G\n'Twas grace that taught my heart to fear,\nG                Em      D\nAnd grace my fears relieved;\nG         G7       C        G\nHow precious did that grace appear\nEm        D        G\nThe hour I first believed.\n\n[VERSE 3]\nG                 C        G\nThrough many dangers, toils and snares,\nG              Em      D\nI have already come;\nG         G7         C        G\n'Tis grace hath brought me safe thus far,\nEm        D        G\nAnd grace will lead me home.\n\n[VERSE 4]\nG                    C          G\nWhen we've been there ten thousand years,\nG               Em      D\nBright shining as the sun,\nG         G7         C        G\nWe've no less days to sing God's praise\nEm        D        G\nThan when we'd first begun."),
        WorshipSong(id: "hy_02", category: .hymns, title: "How Great Thou Art", artist: "Carl Boberg / Stuart Hine", originalKey: "Bb", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Bb", "Eb", "Bb", "F7", "Bb"], lyricSnippet: "Then sings my soul, my Savior God, to Thee: How great Thou art...", fullSheet: nil),
        WorshipSong(id: "hy_03", category: .hymns, title: "Great Is Thy Faithfulness", artist: "Thomas Chisholm", originalKey: "D", bpm: 66, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "G", "A7", "D", "Bm", "E7", "A"], lyricSnippet: "Great is Thy faithfulness! Morning by morning new mercies I see...", fullSheet: nil),
        WorshipSong(id: "hy_04", category: .hymns, title: "It Is Well With My Soul", artist: "Horatio Spafford", originalKey: "C", bpm: 64, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "Am", "Dm", "G7", "C"], lyricSnippet: "When peace like a river attendeth my way... it is well with my soul...", fullSheet: "[VERSE 1]\nC                  Am       Dm      G7\nWhen peace like a river attendeth my way,\nG7                   C\nWhen sorrows like sea billows roll;\nC                  Am       Dm       G7\nWhatever my lot, Thou hast taught me to say,\nDm         G7            C\nIt is well, it is well with my soul.\n\n[CHORUS]\nC          G7\nIt is well (it is well) with my soul (with my soul),\nDm         G7            C\nIt is well, it is well with my soul.\n\n[VERSE 2]\nC                    Am        Dm     G7\nThough Satan should buffet, though trials should come,\nG7                        C\nLet this blest assurance control,\nC                    Am       Dm      G7\nThat Christ hath regarded my helpless estate,\nDm            G7            C\nAnd hath shed His own blood for my soul.\n\n[VERSE 3]\nC                   Am         Dm       G7\nMy sin—oh, the bliss of this glorious thought!—\nG7                      C\nMy sin, not in part but the whole,\nC                   Am        Dm      G7\nIs nailed to the cross, and I bear it no more,\nDm              G7             C\nPraise the Lord, praise the Lord, O my soul!"),
        WorshipSong(id: "hy_05", category: .hymns, title: "Holy, Holy, Holy! Lord God Almighty", artist: "Reginald Heber", originalKey: "D", bpm: 76, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "Bm", "A", "D", "G", "D"], lyricSnippet: "Holy, holy, holy! Lord God Almighty! Early in the morning our song shall rise...", fullSheet: "[VERSE 1]\nD          Bm         A         D\nHoly, holy, holy! Lord God Almighty!\nG           D               A          D\nEarly in the morning our song shall rise to Thee;\nD          Bm         A           D\nHoly, holy, holy, merciful and mighty!\nBm          G         A         D\nGod in three Persons, blessed Trinity!\n\n[VERSE 2]\nD          Bm         A              D\nHoly, holy, holy! All the saints adore Thee,\nG              D              A          D\nCasting down their golden crowns around the glassy sea;\nD           Bm           A            D\nCherubim and seraphim falling down before Thee,\nBm            G          A         D\nWhich wert, and art, and evermore shalt be.\n\n[VERSE 3]\nD          Bm             A               D\nHoly, holy, holy! Though the darkness hide Thee,\nG               D             A         D\nThough the eye of sinful man Thy glory may not see;\nD        Bm        A              D\nOnly Thou art holy; there is none beside Thee,\nBm           G         A        D\nPerfect in power, in love, and purity."),
        WorshipSong(id: "hy_06", category: .hymns, title: "Be Thou My Vision", artist: "Traditional Irish Hymn", originalKey: "Eb", bpm: 72, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Eb", "Cm", "Ab", "Bb", "Eb"], lyricSnippet: "Be Thou my Vision, O Lord of my heart; naught be all else to me...", fullSheet: "[VERSE 1]\nEb              Cm         Ab         Bb\nBe Thou my Vision, O Lord of my heart;\nAb             Eb             Bb          Eb\nNaught be all else to me, save that Thou art—\nCm              Ab          Eb          Bb\nThou my best thought, by day or by night,\nEb         Ab           Bb           Eb\nWaking or sleeping, Thy presence my light.\n\n[VERSE 2]\nEb             Cm          Ab        Bb\nBe Thou my Wisdom, and Thou my true Word;\nAb           Eb            Bb          Eb\nI ever with Thee and Thou with me, Lord;\nCm              Ab        Eb         Bb\nThou my great Father, I Thy true son;\nEb           Ab         Bb            Eb\nThou in me dwelling, and I with Thee one.\n\n[VERSE 3]\nEb            Cm          Ab         Bb\nHigh King of heaven, my victory won,\nAb             Eb              Bb           Eb\nMay I reach heaven's joys, O bright heav'n's Sun!\nCm            Ab           Eb          Bb\nHeart of my own heart, whatever befall,\nEb          Ab        Bb         Eb\nStill be my Vision, O Ruler of all."),
        WorshipSong(id: "hy_07", category: .hymns, title: "Blessed Assurance", artist: "Fanny Crosby", originalKey: "D", bpm: 74, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "G", "D", "Bm", "E7", "A"], lyricSnippet: "Blessed assurance, Jesus is mine! Oh, what a foretaste of glory divine...", fullSheet: "[VERSE 1]\nD                G          D\nBlessed assurance, Jesus is mine!\nBm               E7           A\nOh, what a foretaste of glory divine!\nD                G           D\nHeir of salvation, purchase of God,\nG              A             D\nBorn of His Spirit, washed in His blood.\n\n[CHORUS]\nD              G           D\nThis is my story, this is my song,\nG               E7         A\nPraising my Savior all the day long;\nD              G           D\nThis is my story, this is my song,\nG               A         D\nPraising my Savior all the day long.\n\n[VERSE 2]\nD                 G           D\nPerfect submission, perfect delight,\nBm                E7             A\nVisions of rapture now burst on my sight;\nD                  G           D\nAngels descending, bring from above\nG             A              D\nEchoes of mercy, whispers of love."),
        WorshipSong(id: "hy_08", category: .hymns, title: "What A Friend We Have In Jesus", artist: "Joseph Scriven", originalKey: "F", bpm: 70, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "Bb", "F", "C7", "F"], lyricSnippet: "What a friend we have in Jesus, all our sins and griefs to bear...", fullSheet: "[VERSE 1]\nF                    Bb\nWhat a friend we have in Jesus,\nF                   C7\nAll our sins and griefs to bear!\nF                  Bb\nWhat a privilege to carry\nF         C7        F\nEverything to God in prayer!\n\n[VERSE 2]\nC7                   F\nOh, what peace we often forfeit,\nBb          F         C7\nOh, what needless pain we bear,\nF                  Bb\nAll because we do not carry\nF         C7        F\nEverything to God in prayer!\n\n[VERSE 3]\nF                   Bb\nHave we trials and temptations?\nF                   C7\nIs there trouble anywhere?\nF                    Bb\nWe should never be discouraged—\nF       C7          F\nTake it to the Lord in prayer."),
        WorshipSong(id: "hy_09", category: .hymns, title: "To God Be The Glory", artist: "Fanny Crosby", originalKey: "G", bpm: 84, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D7", "G", "C", "G", "D7", "G"], lyricSnippet: "To God be the glory, great things He hath done...", fullSheet: nil),
        WorshipSong(id: "hy_10", category: .hymns, title: "The Old Rugged Cross", artist: "George Bennard", originalKey: "Bb", bpm: 66, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Bb", "Eb", "F7", "Bb"], lyricSnippet: "So I'll cherish the old rugged cross, till my trophies at last I lay down...", fullSheet: nil),
        WorshipSong(id: "hy_11", category: .hymns, title: "Nothing But The Blood", artist: "Robert Lowry", originalKey: "G", bpm: 78, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "Em", "C", "D", "G"], lyricSnippet: "What can wash away my sin? Nothing but the blood of Jesus...", fullSheet: nil),
        WorshipSong(id: "hy_12", category: .hymns, title: "Turn Your Eyes Upon Jesus", artist: "Helen Howarth Lemmel", originalKey: "F", bpm: 64, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "C7", "Dm", "Bb", "Gm", "C"], lyricSnippet: "Turn your eyes upon Jesus, look full in His wonderful face...", fullSheet: nil),
        WorshipSong(id: "hy_13", category: .hymns, title: "I Have Decided To Follow Jesus", artist: "Traditional", originalKey: "C", bpm: 74, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "C7", "F", "C", "Am", "G", "C"], lyricSnippet: "I have decided to follow Jesus, no turning back, no turning back...", fullSheet: nil),
        WorshipSong(id: "hy_14", category: .hymns, title: "Come Thou Fount Of Every Blessing", artist: "Robert Robinson", originalKey: "D", bpm: 76, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "A", "G", "D", "Bm", "A", "D"], lyricSnippet: "Come, Thou Fount of every blessing, tune my heart to sing Thy grace...", fullSheet: "[VERSE 1]\nD            A        G         D\nCome, Thou Fount of every blessing,\nD           A           D\nTune my heart to sing Thy grace;\nD            A         G        D\nStreams of mercy, never ceasing,\nD          A           D\nCall for songs of loudest praise.\n\n[VERSE 2]\nBm           G         D         A\nTeach me some melodious sonnet,\nBm           G            D\nSung by flaming tongues above.\nD           A         G          D\nPraise the mount! I'm fixed upon it,\nD          A          D\nMount of Thy redeeming love.\n\n[VERSE 3]\nD            A          G        D\nO to grace how great a debtor\nD         A            D\nDaily I'm constrained to be!\nD            A         G        D\nLet Thy goodness, like a fetter,\nD            A          D\nBind my wandering heart to Thee."),
        WorshipSong(id: "hy_15", category: .hymns, title: "Tis So Sweet To Trust In Jesus", artist: "Louisa M. R. Stead", originalKey: "Ab", bpm: 74, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Ab", "Db", "Ab", "Eb7", "Ab"], lyricSnippet: "Jesus, Jesus, how I trust Him! How I've proved Him o'er and o'er...", fullSheet: nil),
        WorshipSong(id: "hy_16", category: .hymns, title: "Because He Lives", artist: "Bill & Gloria Gaither", originalKey: "Ab", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Ab", "Db", "Ab", "Fm", "Bb7", "Eb"], lyricSnippet: "Because He lives, I can face tomorrow, because He lives, all fear is gone...", fullSheet: nil),
        WorshipSong(id: "hy_17", category: .hymns, title: "Joyful, Joyful, We Adore Thee", artist: "Henry van Dyke / Beethoven", originalKey: "G", bpm: 92, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D", "G", "C", "G", "D", "G"], lyricSnippet: "Joyful, joyful, we adore Thee, God of glory, Lord of love...", fullSheet: nil),
        WorshipSong(id: "hy_18", category: .hymns, title: "A Mighty Fortress Is Our God", artist: "Martin Luther", originalKey: "C", bpm: 82, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["C", "G", "Am", "F", "G", "C"], lyricSnippet: "A mighty fortress is our God, a bulwark never failing...", fullSheet: nil),
        WorshipSong(id: "hy_19", category: .hymns, title: "Crown Him With Many Crowns", artist: "Matthew Bridges", originalKey: "D", bpm: 86, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["D", "Bm", "G", "A", "D"], lyricSnippet: "Crown Him with many crowns, the Lamb upon His throne...", fullSheet: nil),
        WorshipSong(id: "hy_20", category: .hymns, title: "Doxology (Praise God From Whom All Blessings Flow)", artist: "Thomas Ken", originalKey: "G", bpm: 72, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["G", "D", "Em", "Bm", "C", "G", "D", "G"], lyricSnippet: "Praise God, from Whom all blessings flow; praise Him, all creatures here below...", fullSheet: "[DOXOLOGY (FULL)]\nG            D         Em       Bm\nPraise God, from Whom all blessings flow;\nC           G        D        G\nPraise Him, all creatures here below;\nEm         D        C         G\nPraise Him above, ye heav'nly host;\nC            G       D       G\nPraise Father, Son, and Holy Ghost. Amen."),
        WorshipSong(id: "co_01", category: .contemporary, title: "Let It Be", artist: "The Beatles", originalKey: "C", bpm: 74, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "G", "Am", "F"], lyricSnippet: "When I find myself in times of trouble, Mother Mary comes to me...", fullSheet: nil),
        WorshipSong(id: "co_02", category: .contemporary, title: "Hallelujah", artist: "Leonard Cohen / Jeff Buckley", originalKey: "C", bpm: 60, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "Am", "C", "Am", "F", "G", "C"], lyricSnippet: "I heard there was a secret chord that David played and it pleased the Lord...", fullSheet: nil),
        WorshipSong(id: "co_03", category: .contemporary, title: "River Flows In You", artist: "Yiruma", originalKey: "A", bpm: 68, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["F#m", "D", "A", "E"], lyricSnippet: "Solo lyrical piano motif in A Major / F# minor...", fullSheet: nil),
        WorshipSong(id: "co_04", category: .contemporary, title: "Kiss The Rain", artist: "Yiruma", originalKey: "Ab", bpm: 66, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Fm", "Db", "Ab", "Eb"], lyricSnippet: "Expressive contemporary solo piano ballad...", fullSheet: nil),
        WorshipSong(id: "co_05", category: .contemporary, title: "Canon in D", artist: "Johann Pachelbel", originalKey: "D", bpm: 64, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "A", "Bm", "F#m", "G", "D", "G", "A"], lyricSnippet: "Classic Baroque harmonic progression in D Major...", fullSheet: nil),
        WorshipSong(id: "co_06", category: .contemporary, title: "Clair de Lune", artist: "Claude Debussy", originalKey: "Db", bpm: 58, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Db", "Fm7", "Gb", "Ebm7", "Ab7"], lyricSnippet: "Impressionist moonlit piano nocturne in Db Major...", fullSheet: nil),
        WorshipSong(id: "co_07", category: .contemporary, title: "Someone Like You", artist: "Adele", originalKey: "A", bpm: 68, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["A", "E/G#", "F#m", "D"], lyricSnippet: "Never mind, I'll find someone like you...", fullSheet: nil),
        WorshipSong(id: "co_08", category: .contemporary, title: "All Of Me", artist: "John Legend", originalKey: "Ab", bpm: 63, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Fm", "Db", "Ab", "Eb"], lyricSnippet: "Cause all of me loves all of you...", fullSheet: nil),
        WorshipSong(id: "co_09", category: .contemporary, title: "A Thousand Years", artist: "Christina Perri", originalKey: "Bb", bpm: 68, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Bb", "Gm7", "Eb", "F"], lyricSnippet: "I have died everyday waiting for you...", fullSheet: nil),
        WorshipSong(id: "co_10", category: .contemporary, title: "Perfect", artist: "Ed Sheeran", originalKey: "Ab", bpm: 63, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Ab", "Fm", "Db", "Eb"], lyricSnippet: "Baby, I'm dancing in the dark with you between my arms...", fullSheet: nil),
        WorshipSong(id: "co_11", category: .contemporary, title: "You Raise Me Up", artist: "Josh Groban / Secret Garden", originalKey: "Eb", bpm: 64, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Eb", "Ab", "Eb", "Bb", "Cm", "Ab", "Bb"], lyricSnippet: "You raise me up, so I can stand on mountains...", fullSheet: nil),
        WorshipSong(id: "co_12", category: .contemporary, title: "Bridge Over Troubled Water", artist: "Simon & Garfunkel", originalKey: "Eb", bpm: 66, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["Eb", "Ab", "Eb", "Cm", "Ab", "Bb"], lyricSnippet: "Like a bridge over troubled water, I will lay me down...", fullSheet: nil),
        WorshipSong(id: "co_13", category: .contemporary, title: "Imagine", artist: "John Lennon", originalKey: "C", bpm: 75, voiceA: "concertGrand", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "Cmaj7", "F"], lyricSnippet: "Imagine all the people living life in peace...", fullSheet: nil),
        WorshipSong(id: "co_14", category: .contemporary, title: "Fix You", artist: "Coldplay", originalKey: "Eb", bpm: 69, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "anthem1", padTimbre: "sanctuary", chords: ["Eb", "Gm7", "Cm7", "Bb"], lyricSnippet: "Lights will guide you home and ignite your bones...", fullSheet: nil),
        WorshipSong(id: "co_15", category: .contemporary, title: "The Scientist", artist: "Coldplay", originalKey: "F", bpm: 73, voiceA: "feltPiano", voiceB: "shimmerPad", padMode: "breath", padTimbre: "sanctuary", chords: ["Dm7", "Bb", "F", "Csus4"], lyricSnippet: "Nobody said it was easy, it's such a shame for us to part...", fullSheet: nil),
        WorshipSong(id: "co_16", category: .contemporary, title: "What A Wonderful World", artist: "Louis Armstrong", originalKey: "F", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["F", "Am", "Bb", "Am", "Gm7", "C7"], lyricSnippet: "I see trees of green, red roses too, I see them bloom for me and you...", fullSheet: nil),
        WorshipSong(id: "co_17", category: .contemporary, title: "Kahit Maputi Na Ang Buhok Ko", artist: "Rey Valera (OPM Classic)", originalKey: "G", bpm: 70, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["G", "Bm7", "C2", "Am7", "D"], lyricSnippet: "Kung tayo ay matanda na, sana'y di tayo magbago...", fullSheet: nil),
        WorshipSong(id: "co_18", category: .contemporary, title: "You've Got A Friend", artist: "Carole King / James Taylor", originalKey: "A", bpm: 74, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["A", "D", "F#m", "E"], lyricSnippet: "When you're down and troubled and you need some loving care...", fullSheet: nil),
        WorshipSong(id: "co_19", category: .contemporary, title: "Moon River", artist: "Henry Mancini", originalKey: "C", bpm: 64, voiceA: "feltPiano", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["C", "Am", "F", "C", "F", "C", "Dm7", "G7"], lyricSnippet: "Moon river, wider than a mile, I'm crossing you in style someday...", fullSheet: nil),
        WorshipSong(id: "co_20", category: .contemporary, title: "A Whole New World", artist: "Alan Menken", originalKey: "D", bpm: 68, voiceA: "concertGrand", voiceB: "analogStrings", padMode: "breath", padTimbre: "sanctuary", chords: ["D", "G/D", "D", "Bm", "G", "A"], lyricSnippet: "I can show you the world, shining, shimmering, splendid...", fullSheet: nil)
    ]

    init() {
        self.currentSong = Self.catalog[0]
        self.setlist = [
            SetlistItem(songId: "en_01", customKey: "E"),
            SetlistItem(songId: "tl_01", customKey: "G"),
            SetlistItem(songId: "en_02", customKey: "Ab")
        ]
        loadSaved()
    }

    func song(forId id: String) -> WorshipSong {
        Self.catalog.first(where: { $0.id == id }) ?? Self.catalog[0]
    }

    func addToSetlist(_ song: WorshipSong) {
        setlist.append(SetlistItem(songId: song.id, customKey: song.originalKey))
        activeSetlistIndex = max(0, setlist.count - 1)
        save()
    }

    func removeSetlistItem(at index: Int) {
        guard setlist.indices.contains(index) else { return }
        setlist.remove(at: index)
        if activeSetlistIndex >= setlist.count {
            activeSetlistIndex = max(0, setlist.count - 1)
        }
        save()
    }

    func clearSetlist() {
        setlist.removeAll()
        activeSetlistIndex = 0
        save()
    }

    func moveSetlistItem(from index: Int, offset: Int) {
        let target = index + offset
        guard setlist.indices.contains(index), setlist.indices.contains(target) else { return }
        setlist.swapAt(index, target)
        if activeSetlistIndex == index {
            activeSetlistIndex = target
        } else if activeSetlistIndex == target {
            activeSetlistIndex = index
        }
        save()
    }

    func formattedSheet(for song: WorshipSong, semitones: Int) -> String {
        if let custom = customLyrics[song.id], !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return ChordTransposer.transposeSheet(custom, semitones: semitones)
        }
        if let presetFull = song.fullSheet {
            return ChordTransposer.transposeSheet(presetFull, semitones: semitones)
        }
        let shifted = song.chords.map { ChordTransposer.transposeChord($0, semitones: semitones) }
        let c1 = shifted.indices.contains(0) ? shifted[0] : song.originalKey
        let c2 = shifted.indices.contains(1) ? shifted[1] : c1
        let c3 = shifted.indices.contains(2) ? shifted[2] : c1
        let c4 = shifted.indices.contains(3) ? shifted[3] : c2
        let effKey = ChordTransposer.transposeKey(song.originalKey, semitones: semitones)

        return """
[INTRO — Soft Pad & Piano]
|  \(c1)   |  \(c2)   |  \(c3)   |  \(c4)  |
Set Pad to \(effKey) · Tempo \(song.bpm) BPM

[VERSE 1]
\(c1)   \(c2)   \(c3)   \(c4)
\(song.lyricSnippet)

[PRE-CHORUS]
\(c4)   \(c2)   \(c3)   \(c4)
(Open Swell Filter into Chorus)

[CHORUS]
\(c1)   \(c2)   \(c3)   \(c4)
\(song.lyricSnippet)

[BRIDGE — Build & Soak]
|  \(c4)   |  \(c2)   |  \(c3)   |  \(c1)  |
(Tap Edit Lyrics above to paste your church's full custom lyrics with chords!)
"""
    }

    func saveCustomLyrics(songId: String, text: String) {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            customLyrics.removeValue(forKey: songId)
        } else {
            customLyrics[songId] = text
        }
        save()
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(setlist) {
            UserDefaults.standard.set(encoded, forKey: setlistKey)
        }
        if let encLyr = try? JSONEncoder().encode(customLyrics) {
            UserDefaults.standard.set(encLyr, forKey: lyricsKey)
        }
    }

    private func loadSaved() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: setlistKey) ?? defaults.data(forKey: legacySetlistKey),
           let decoded = try? JSONDecoder().decode([SetlistItem].self, from: data),
           !decoded.isEmpty {
            setlist = decoded
        }
        if let lyrData = defaults.data(forKey: lyricsKey) ?? defaults.data(forKey: legacyLyricsKey),
           let decodedLyr = try? JSONDecoder().decode([String: String].self, from: lyrData) {
            customLyrics = decodedLyr
        }
    }
}
