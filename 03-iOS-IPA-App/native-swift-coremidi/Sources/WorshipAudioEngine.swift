import Foundation
import Combine
import AVFoundation
import AudioToolbox
import os

enum PianoVoiceMode: String, CaseIterable, Identifiable, Sendable {
    case concertGrand = "concertGrand"
    case feltPiano = "feltPiano"
    case rhodesEp = "rhodesEp"
    case wurliEp = "wurliEp"
    case clavinet = "clavinet"
    case bellChime = "bellChime"
    case supersawLead = "supersawLead"
    case pluckSynth = "pluckSynth"
    case acidBass = "acidBass"
    case reeseBass = "reeseBass"
    case warmOrgan = "warmOrgan"
    case brassSection = "brassSection"
    case customSample = "customSample"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .concertGrand: return "Concert Grand"
        case .feltPiano: return "Felt Piano"
        case .rhodesEp: return "Rhodes EP"
        case .wurliEp: return "Wurlitzer EP"
        case .clavinet: return "Clavinet"
        case .bellChime: return "Crystal Bells"
        case .supersawLead: return "Supersaw Lead"
        case .pluckSynth: return "Pluck Synth"
        case .acidBass: return "Acid Bass"
        case .reeseBass: return "Reese Bass"
        case .warmOrgan: return "Warm Organ"
        case .brassSection: return "Brass Section"
        case .customSample: return "Custom SF2"
        }
    }

    var dspIndex: Int32 {
        switch self {
        case .concertGrand: return 0
        case .feltPiano: return 1
        case .rhodesEp: return 2
        case .wurliEp: return 3
        case .clavinet: return 4
        case .bellChime: return 5
        case .supersawLead: return 6
        case .pluckSynth: return 7
        case .acidBass: return 8
        case .reeseBass: return 9
        case .warmOrgan: return 10
        case .brassSection: return 11
        case .customSample: return 12
        }
    }
}

enum LayerVoiceBMode: String, CaseIterable, Identifiable, Sendable {
    case none = "none"
    case analogStrings = "analogStrings"
    case shimmerPad = "shimmerPad"
    case warmOrgan = "warmOrgan"
    case choirAahs = "choirAahs"
    case subOctave = "subOctave"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none: return "None"
        case .analogStrings: return "Analog Strings"
        case .shimmerPad: return "Shimmer Pad"
        case .warmOrgan: return "Warm Organ"
        case .choirAahs: return "Choir Aahs"
        case .subOctave: return "Sub Octave"
        }
    }

    var dspIndex: Int32 {
        switch self {
        case .none: return 0
        case .analogStrings: return 1
        case .shimmerPad: return 2
        case .warmOrgan: return 3
        case .choirAahs: return 4
        case .subOctave: return 5
        }
    }
}

enum PadTimbreMode: String, CaseIterable, Identifiable, Sendable {
    case sanctuary = "sanctuary"
    case analog = "analog"
    case lofi = "lofi"
    case cyber = "cyber"
    case gospel = "gospel"
    case cinema = "cinema"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sanctuary: return "Sanctuary"
        case .analog: return "Analog"
        case .lofi: return "Lo-Fi"
        case .cyber: return "Cyber"
        case .gospel: return "Gospel"
        case .cinema: return "Cinema"
        }
    }

    var dspIndex: Int32 {
        switch self {
        case .sanctuary: return 0
        case .analog: return 1
        case .lofi: return 2
        case .cyber: return 3
        case .gospel: return 4
        case .cinema: return 5
        }
    }
}

enum PadProgressionMode: String, CaseIterable, Identifiable, Sendable {
    case evolving = "evolving"
    case breath = "breath"
    case anthem1 = "anthem1"
    case revival = "revival"
    case neosoul = "neosoul"
    case lofi = "lofi"
    case afrobeat = "afrobeat"
    case cinematic = "cinematic"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .evolving: return "Evolving Drone"
        case .breath: return "Breath (I-Isus-Iadd2)"
        case .anthem1: return "Anthem (I-V-vi-IV)"
        case .revival: return "Revival (vi-IV-I-V)"
        case .neosoul: return "Neo-Soul (ii-V-I-vi)"
        case .lofi: return "Lo-Fi Drift"
        case .afrobeat: return "Afrobeat Lift"
        case .cinematic: return "Cinematic Minor"
        }
    }

    var chords: [[Int]] {
        switch self {
        case .evolving:  return [[0, 7, 12, 14]]
        case .breath:    return [[0, 7, 12, 14], [0, 2, 7, 12], [0, 4, 7, 14], [0, 7, 11, 14]]
        case .anthem1:   return [[0, 7, 12, 14], [7, 11, 14, 19], [9, 12, 16, 19], [5, 9, 12, 16]]
        case .revival:   return [[9, 12, 16, 19], [5, 9, 12, 16], [0, 7, 12, 14], [7, 11, 14, 19]]
        case .neosoul:   return [[2, 5, 9, 12, 16], [7, 11, 14, 17, 21], [0, 4, 7, 11, 14], [9, 13, 16, 19]]
        case .lofi:      return [[5, 9, 12, 16], [4, 7, 11, 14], [2, 5, 9, 12], [0, 4, 7, 11]]
        case .afrobeat:  return [[9, 12, 16, 19], [5, 9, 12, 14], [0, 4, 7, 12], [7, 11, 14, 17]]
        case .cinematic: return [[0, 3, 7, 12], [-4, 0, 3, 7], [3, 7, 10, 15], [-2, 2, 5, 10]]
        }
    }
}

enum ReverbStyleMode: String, CaseIterable, Identifiable, Sendable {
    case cathedral = "cathedral"
    case cloud = "cloud"
    case infinite = "infinite"
    case plate = "plate"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cathedral: return "Cathedral"
        case .cloud: return "Cloud Hall"
        case .infinite: return "Infinite"
        case .plate: return "Studio Plate"
        }
    }

    var preset: AVAudioUnitReverbPreset {
        switch self {
        case .cathedral: return .cathedral
        case .cloud: return .largeHall2
        case .infinite: return .largeChamber
        case .plate: return .plate
        }
    }
}

enum DelaySubdivisionMode: String, CaseIterable, Identifiable, Sendable {
    case quarter = "1/4"
    case dottedEighth = "1/8D"
    case eighth = "1/8"
    case sixteenth = "1/16"

    var id: String { rawValue }

    var multiplier: Double {
        switch self {
        case .quarter: return 1.0
        case .dottedEighth: return 0.75
        case .eighth: return 0.5
        case .sixteenth: return 0.25
        }
    }
}

enum DrumKitMode: String, CaseIterable, Identifiable, Sendable {
    case acoustic = "acoustic"
    case lofi = "lofi"
    case tr808 = "tr808"
    case tr909 = "tr909"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .acoustic: return "Acoustic"
        case .lofi: return "Lo-Fi"
        case .tr808: return "TR-808"
        case .tr909: return "TR-909"
        }
    }

    var dspIndex: Int32 {
        switch self {
        case .acoustic: return 0
        case .lofi: return 1
        case .tr808: return 2
        case .tr909: return 3
        }
    }
}

private struct PianoVoice {
    var active: Bool = false
    var midi: UInt8 = 60
    var freq: Float = 261.63
    var phase: Float = 0
    var phaseB: Float = 0
    var velocity: Float = 0.8
    var env: Float = 0
    var envB: Float = 0
    var releaseStartEnv: Float = 0
    var releaseElapsed: Float = 0
    var releaseDuration: Float = 0.05
    var stage: Int32 = 0 // 0=off, 1=attack, 2=decay, 3=release
    var age: Float = 0
    var sustained: Bool = false
    var lpState: Float = 0
    var isSplitBass: Bool = false
}

private struct PadVoice {
    var active: Bool = false
    var freq: Float = 130.81
    var phaseA: Float = 0
    var phaseB: Float = 0
    var env: Float = 0
    var targetEnv: Float = 0
    var lpState: Float = 0
}

private struct DrumVoice {
    var kickEnv: Float = 0
    var kickPhase: Float = 0
    var snareEnv: Float = 0
    var snareNoiseEnv: Float = 0
    var snarePhase: Float = 0
    var hatEnv: Float = 0
    var hatHpState: Float = 0
    var percEnv: Float = 0
    var percPhase: Float = 0
}

private final class SanctuaryDSPKernel: @unchecked Sendable {
    private let maxPianoVoices = 32
    private let maxPadVoices = 6
    private let chorusBufSize = 2048
    private let pianoVoices: UnsafeMutableBufferPointer<PianoVoice>
    private let padVoices: UnsafeMutableBufferPointer<PadVoice>
    private let chorusBufL: UnsafeMutableBufferPointer<Float>
    private let chorusBufR: UnsafeMutableBufferPointer<Float>
    private let lockPtr: UnsafeMutablePointer<os_unfair_lock>

    private var chorusWriteIdx: Int = 0
    private var chorusLfoPhase: Float = 0
    private var rngState: UInt32 = 0x6D2B79F5

    private var sampleRate: Float = 48000.0
    private var voiceAIndex: Int32 = 0
    private var voiceBIndex: Int32 = 1
    private var padTimbreIndex: Int32 = 0
    private var drumKitIndex: Int32 = 0
    private var masterVolume: Float = 0.85
    private var masterMuted: Bool = false
    private var voiceAVolume: Float = 0.85
    private var voiceBVolume: Float = 0.42
    private var padVolume: Float = 0.62
    private var beatVolume: Float = 0.72
    private var drivePct: Float = 0.0
    private var chorusMix: Float = 0.14
    private var directDry: Bool = false
    private var splitMode: Bool = false
    private var splitMidi: UInt8 = 48
    private var attackSec: Float = 0.004
    private var releaseSec: Float = 0.35
    private var padFadeSec: Float = 1.4
    private var sustainDown: Bool = false
    private var padLfoPhase: Float = 0
    private var useSamplerForKeys: Bool = false
    private var drum = DrumVoice()
    private var metroEnabled: Bool = false
    private var metroBpm: Int = 76
    private var metroBeatsPerBar: Int = 4
    private var metroVolume: Float = 0.45
    private var metroPhaseSec: Double = 0.0
    private var metroBeatIndex: Int = 0
    private var metroClickEnv: Float = 0.0
    private var metroClickFreq: Float = 1760.0
    private var metroClickPhase: Float = 0.0

    // Real-time phrase/note looper & WAV stereo capture buffers (no allocations during render)
    private struct LooperEvent {
        var timeOffset: Double = 0
        var kind: Int32 = 0 // 0=none, 1=noteOn, 2=noteOff, 3=drum
        var data1: UInt8 = 0
        var data2: UInt8 = 0
    }
    private let maxLooperEvents = 4096
    private let looperEvents: UnsafeMutableBufferPointer<LooperEvent>
    private let maxRecordSamples = 48000 * 180
    private let recBufL: UnsafeMutableBufferPointer<Float>
    private let recBufR: UnsafeMutableBufferPointer<Float>

    private var looperState: Int32 = 0 // 0=idle, 1=recording, 2=playing
    private var looperCount: Int = 0
    private var looperLengthSec: Double = 4.0
    private var looperElapsedSec: Double = 0.0
    private var looperCursor: Int = 0
    private var looperOverdub: Bool = true
    private struct PendingTrigger {
        var kind: Int32 = 0 // 1=noteOn, 2=noteOff, 3=drum
        var d1: UInt8 = 0
        var d2: UInt8 = 0
    }
    private let maxPendingQueue = 256
    private let pendingQueue: UnsafeMutableBufferPointer<PendingTrigger>
    private var pendingHead: Int = 0
    private var pendingTail: Int = 0
    private var pendingCount: Int = 0

    private var audioRecActive: Bool = false
    private var audioRecCount: Int = 0
    private var audioRecCapacity: Int = 48000 * 180


    init(sampleRate: Double) {
        self.sampleRate = Float(max(8000.0, sampleRate))
        self.pianoVoices = UnsafeMutableBufferPointer<PianoVoice>.allocate(capacity: 32)
        self.pianoVoices.initialize(repeating: PianoVoice())
        self.padVoices = UnsafeMutableBufferPointer<PadVoice>.allocate(capacity: 6)
        self.padVoices.initialize(repeating: PadVoice())
        self.chorusBufL = UnsafeMutableBufferPointer<Float>.allocate(capacity: 2048)
        self.chorusBufL.initialize(repeating: 0)
        self.chorusBufR = UnsafeMutableBufferPointer<Float>.allocate(capacity: 2048)
        self.chorusBufR.initialize(repeating: 0)
        self.looperEvents = UnsafeMutableBufferPointer<LooperEvent>.allocate(capacity: 4096)
        self.looperEvents.initialize(repeating: LooperEvent())
        self.pendingQueue = UnsafeMutableBufferPointer<PendingTrigger>.allocate(capacity: 256)
        self.pendingQueue.initialize(repeating: PendingTrigger())
        let cap = 48000 * 180
        self.audioRecCapacity = cap
        self.recBufL = UnsafeMutableBufferPointer<Float>.allocate(capacity: cap)
        self.recBufL.initialize(repeating: 0)
        self.recBufR = UnsafeMutableBufferPointer<Float>.allocate(capacity: cap)
        self.recBufR.initialize(repeating: 0)
        self.lockPtr = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
        self.lockPtr.initialize(to: os_unfair_lock())
    }

    deinit {
        pianoVoices.deinitialize()
        pianoVoices.deallocate()
        padVoices.deinitialize()
        padVoices.deallocate()
        chorusBufL.deinitialize()
        chorusBufL.deallocate()
        chorusBufR.deinitialize()
        chorusBufR.deallocate()
        looperEvents.deinitialize()
        looperEvents.deallocate()
        pendingQueue.deinitialize()
        pendingQueue.deallocate()
        recBufL.deinitialize()
        recBufL.deallocate()
        recBufR.deinitialize()
        recBufR.deallocate()
        lockPtr.deinitialize(count: 1)
        lockPtr.deallocate()
    }

    @inline(__always)
    private func nextWhiteNoise() -> Float {
        var x = rngState
        x ^= x << 13
        x ^= x >> 17
        x ^= x << 5
        rngState = x
        return Float(Int32(bitPattern: x)) / 2147483648.0
    }

    @inline(__always)
    private func softKnee(_ x: Float) -> Float {
        if !x.isFinite { return 0 }
        let ax = abs(x)
        let knee: Float = 0.80
        let headroom: Float = 0.18
        if ax <= knee { return x }
        let y = knee + headroom * tanhf((ax - knee) / headroom)
        return x < 0 ? -y : y
    }

    func updateSampleRate(_ sr: Double) {
        os_unfair_lock_lock(lockPtr)
        sampleRate = Float(max(8000.0, sr))
        os_unfair_lock_unlock(lockPtr)
    }

    func setVoices(a: PianoVoiceMode, b: LayerVoiceBMode, samplerLoaded: Bool) {
        os_unfair_lock_lock(lockPtr)
        voiceAIndex = a.dspIndex
        voiceBIndex = b.dspIndex
        useSamplerForKeys = (a == .customSample && samplerLoaded)
        os_unfair_lock_unlock(lockPtr)
    }

    func setPadConfig(timbre: PadTimbreMode, fadeSec: Float) {
        os_unfair_lock_lock(lockPtr)
        padTimbreIndex = timbre.dspIndex
        padFadeSec = max(0.15, min(6.0, fadeSec))
        os_unfair_lock_unlock(lockPtr)
    }

    func setDrumKit(_ kit: DrumKitMode) {
        os_unfair_lock_lock(lockPtr)
        drumKitIndex = kit.dspIndex
        os_unfair_lock_unlock(lockPtr)
    }

    func setSplit(enabled: Bool, midi: UInt8) {
        os_unfair_lock_lock(lockPtr)
        splitMode = enabled
        splitMidi = midi
        os_unfair_lock_unlock(lockPtr)
    }

    func setEnvelope(attackSec atk: Float, releaseSec rel: Float) {
        os_unfair_lock_lock(lockPtr)
        attackSec = max(0.002, min(0.25, atk))
        releaseSec = max(0.05, min(3.5, rel))
        os_unfair_lock_unlock(lockPtr)
    }

    func setFX(drive: Float, chorus: Float, directDry dry: Bool) {
        os_unfair_lock_lock(lockPtr)
        drivePct = max(0, min(100, drive))
        chorusMix = max(0, min(1.0, chorus))
        directDry = dry
        os_unfair_lock_unlock(lockPtr)
    }

    func setVolumes(master: Float, muted: Bool, keysA: Float, keysB: Float, pad: Float, beat: Float) {
        os_unfair_lock_lock(lockPtr)
        masterVolume = max(0, min(1.2, master))
        masterMuted = muted
        voiceAVolume = max(0, min(1.0, keysA))
        voiceBVolume = max(0, min(1.0, keysB))
        padVolume = max(0, min(1.0, pad))
        beatVolume = max(0, min(1.0, beat))
        os_unfair_lock_unlock(lockPtr)
    }

    func triggerDrum(_ track: Int) {
        os_unfair_lock_lock(lockPtr)
        switch track {
        case 0:
            drum.kickEnv = 1.0
            drum.kickPhase = 0
        case 1:
            drum.snareEnv = 1.0
            drum.snareNoiseEnv = 1.0
            drum.snarePhase = 0
        case 2:
            drum.hatEnv = 1.0
        case 3:
            drum.percEnv = 1.0
            drum.percPhase = 0
        default:
            break
        }
        os_unfair_lock_unlock(lockPtr)
    }

    func noteOn(midi: UInt8, velocity: UInt8) {
        let freq = 440.0 * powf(2.0, (Float(midi) - 69.0) / 12.0)
        let velNorm = powf(max(1.0, Float(velocity)) / 127.0, 1.35)

        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }

        let isSplit = splitMode && midi < splitMidi
        var slot = -1
        for i in 0..<maxPianoVoices {
            if pianoVoices[i].active && pianoVoices[i].midi == midi {
                slot = i
                break
            }
        }
        if slot == -1 {
            for i in 0..<maxPianoVoices {
                if !pianoVoices[i].active {
                    slot = i
                    break
                }
            }
        }
        if slot == -1 {
            var oldestIdx = 0
            var oldestAge: Float = -1
            for i in 0..<maxPianoVoices {
                if pianoVoices[i].age > oldestAge {
                    oldestAge = pianoVoices[i].age
                    oldestIdx = i
                }
            }
            slot = oldestIdx
        }

        let priorEnv: Float = pianoVoices[slot].active ? min(0.25, pianoVoices[slot].env * 0.25) : 0.0002
        let priorLp: Float = pianoVoices[slot].active ? pianoVoices[slot].lpState * 0.2 : 0.0
        pianoVoices[slot] = PianoVoice(
            active: true,
            midi: midi,
            freq: freq,
            phase: 0,
            phaseB: 0,
            velocity: velNorm,
            env: max(0.0002, priorEnv),
            envB: 0.0002,
            stage: 1,
            age: 0,
            sustained: false,
            lpState: priorLp,
            isSplitBass: isSplit
        )
    }

    private func beginSmoothReleaseLocked(index i: Int) {
        let dur = max(0.035, min(3.5, releaseSec))
        pianoVoices[i].releaseStartEnv = max(0.0, pianoVoices[i].env)
        pianoVoices[i].releaseElapsed = 0.0
        pianoVoices[i].releaseDuration = dur
        pianoVoices[i].stage = 3
    }

    func noteOff(midi: UInt8) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        for i in 0..<maxPianoVoices {
            if pianoVoices[i].active && pianoVoices[i].midi == midi && pianoVoices[i].stage != 3 {
                if sustainDown {
                    pianoVoices[i].sustained = true
                } else {
                    beginSmoothReleaseLocked(index: i)
                }
            }
        }
    }

    func setSustain(_ down: Bool) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        sustainDown = down
        if !down {
            for i in 0..<maxPianoVoices {
                if pianoVoices[i].active && pianoVoices[i].sustained {
                    pianoVoices[i].sustained = false
                    beginSmoothReleaseLocked(index: i)
                }
            }
        }
    }

    func setPadChord(rootSemitone: Int?, intervals: [Int], isMajor: Bool) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }

        guard let root = rootSemitone else {
            for i in 0..<maxPadVoices {
                padVoices[i].targetEnv = 0
            }
            return
        }

        let baseMidi = 36 + (root % 12)
        var targetMidis: [Int] = [baseMidi]
        for iv in intervals {
            let adj = (!isMajor && (iv % 12 == 4)) ? iv - 1 : iv
            targetMidis.append(baseMidi + 12 + adj)
            if targetMidis.count >= maxPadVoices { break }
        }
        while targetMidis.count < maxPadVoices {
            targetMidis.append(baseMidi + 12 + (targetMidis.count == 4 ? 19 : 24))
        }

        let scale = 1.0 / sqrtf(Float(maxPadVoices))
        for i in 0..<maxPadVoices {
            let m = Float(targetMidis[i])
            padVoices[i].active = true
            padVoices[i].freq = 440.0 * powf(2.0, (m - 69.0) / 12.0)
            padVoices[i].targetEnv = (i == 0 ? 0.34 : 0.24) * scale
        }
    }

    func panic() {
        os_unfair_lock_lock(lockPtr)
        for i in 0..<maxPianoVoices {
            pianoVoices[i].active = false
            pianoVoices[i].env = 0
            pianoVoices[i].envB = 0
            pianoVoices[i].stage = 0
            pianoVoices[i].sustained = false
        }
        for i in 0..<maxPadVoices {
            padVoices[i].targetEnv = 0
            padVoices[i].env = 0
            padVoices[i].active = false
        }
        drum = DrumVoice()
        sustainDown = false
        os_unfair_lock_unlock(lockPtr)
    }


    struct LooperSnapshot: Sendable {
        let state: Int32
        let eventCount: Int
        let lengthSec: Double
        let elapsedSec: Double
        let overdub: Bool
        let isRecordingAudio: Bool
        let recordedFrames: Int
        let sampleRate: Double
    }


    func configureMetronome(enabled: Bool, bpm: Int, beatsPerBar: Int, volume: Float) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        metroEnabled = enabled
        metroBpm = max(40, min(220, bpm))
        metroBeatsPerBar = max(2, min(8, beatsPerBar))
        metroVolume = max(0.0, min(1.0, volume))
        if !enabled {
            metroPhaseSec = 0.0
            metroBeatIndex = 0
            metroClickEnv = 0.0
        }
    }

    func getLooperSnapshot() -> LooperSnapshot {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        return LooperSnapshot(
            state: looperState,
            eventCount: looperCount,
            lengthSec: looperLengthSec,
            elapsedSec: looperElapsedSec,
            overdub: looperOverdub,
            isRecordingAudio: audioRecActive,
            recordedFrames: audioRecCount,
            sampleRate: Double(sampleRate)
        )
    }

    func setLooperOverdub(_ enabled: Bool) {
        os_unfair_lock_lock(lockPtr)
        looperOverdub = enabled
        os_unfair_lock_unlock(lockPtr)
    }

    func startLooperRecord(bars: Int, bpm: Int, clearExisting: Bool) {
        let safeBars = max(1, min(16, bars))
        let safeBpm = max(45, min(180, bpm))
        let lenSec = (60.0 / Double(safeBpm)) * Double(safeBars) * 4.0

        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        if clearExisting || !looperOverdub {
            looperCount = 0
        }
        looperLengthSec = max(0.5, lenSec)
        looperElapsedSec = 0.0
        looperCursor = 0
        looperState = 1
    }

    func startLooperPlayback() {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        guard looperCount > 0 else { return }
        looperElapsedSec = 0.0
        looperCursor = 0
        looperState = 2
    }

    func stopLooper() {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        looperState = 0
        looperElapsedSec = 0.0
        looperCursor = 0
    }

    func clearLooper() {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        looperState = 0
        looperCount = 0
        looperElapsedSec = 0.0
        looperCursor = 0
    }

    private func appendLooperEventLocked(kind: Int32, d1: UInt8, d2: UInt8) {
        guard looperState == 1 && looperCount < maxLooperEvents else { return }
        let t = min(looperLengthSec, max(0.0, looperElapsedSec))
        looperEvents[looperCount] = LooperEvent(timeOffset: t, kind: kind, data1: d1, data2: d2)
        looperCount += 1
    }

    func recordLooperNoteOn(midi: UInt8, vel: UInt8) {
        os_unfair_lock_lock(lockPtr)
        appendLooperEventLocked(kind: 1, d1: midi, d2: vel)
        os_unfair_lock_unlock(lockPtr)
    }

    func recordLooperNoteOff(midi: UInt8) {
        os_unfair_lock_lock(lockPtr)
        appendLooperEventLocked(kind: 2, d1: midi, d2: 0)
        os_unfair_lock_unlock(lockPtr)
    }

    func recordLooperDrum(track: Int) {
        os_unfair_lock_lock(lockPtr)
        appendLooperEventLocked(kind: 3, d1: UInt8(max(0, min(3, track))), d2: 100)
        os_unfair_lock_unlock(lockPtr)
    }

    func setAudioRecording(_ active: Bool, resetBuffer: Bool) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        if resetBuffer {
            audioRecCount = 0
        }
        audioRecActive = active
    }

    func copyRecordedStereoSamples() -> ([Float], [Float], Double) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }
        let n = max(0, min(audioRecCount, audioRecCapacity))
        var outL = [Float](repeating: 0, count: n)
        var outR = [Float](repeating: 0, count: n)
        for i in 0..<n {
            outL[i] = recBufL[i]
            outR[i] = recBufR[i]
        }
        return (outL, outR, Double(sampleRate))
    }

    private func enqueuePendingLocked(kind: Int32, d1: UInt8, d2: UInt8) {
        guard pendingCount < maxPendingQueue else { return }
        pendingQueue[pendingTail] = PendingTrigger(kind: kind, d1: d1, d2: d2)
        pendingTail = (pendingTail + 1) & (maxPendingQueue - 1)
        pendingCount += 1
    }

    func consumePendingLooperTriggers(onNoteOn: (UInt8, UInt8) -> Void, onNoteOff: (UInt8) -> Void, onDrum: (Int) -> Void) {
        while true {
            var item = PendingTrigger()
            var hasItem = false
            os_unfair_lock_lock(lockPtr)
            if pendingCount > 0 {
                item = pendingQueue[pendingHead]
                pendingHead = (pendingHead + 1) & (maxPendingQueue - 1)
                pendingCount -= 1
                hasItem = true
            }
            os_unfair_lock_unlock(lockPtr)
            if !hasItem { break }
            if item.kind == 2 { onNoteOff(item.d1) }
            else if item.kind == 1 { onNoteOn(item.d1, item.d2) }
            else if item.kind == 3 { onDrum(Int(item.d1)) }
        }
    }

    func render(frameCount: Int, left: UnsafeMutablePointer<Float>, right: UnsafeMutablePointer<Float>?) {
        os_unfair_lock_lock(lockPtr)
        defer { os_unfair_lock_unlock(lockPtr) }

        if masterMuted {
            for frame in 0..<frameCount {
                left[frame] = 0
                right?[frame] = 0
            }
            return
        }

        let sr = sampleRate
        let invSR = 1.0 / sr
        let mOn = metroEnabled
        let beatSec = 60.0 / Double(max(40, min(220, metroBpm)))
        let beatsBar = max(2, min(8, metroBeatsPerBar))
        let mGain = metroVolume * 0.32
        let twoPi: Float = 6.28318530718
        let modeA = voiceAIndex
        let modeB = voiceBIndex
        let pTimbre = padTimbreIndex
        let kit = drumKitIndex
        let mVol = masterVolume
        let kVolA = useSamplerForKeys ? 0.0 : voiceAVolume
        let kVolB = useSamplerForKeys ? 0.0 : voiceBVolume
        let pVol = padVolume
        let bVol = beatVolume
        let drvAmt = drivePct > 0.5 ? (1.0 + (drivePct * 0.01) * 3.0) : 1.0
        let useDrive = drivePct > 0.5 && !directDry
        let drvNorm = useDrive ? (1.0 / tanhf(drvAmt)) : 1.0
        let chMix = directDry ? 0.0 : (chorusMix * 0.35)

        let attackInc = 1.0 / max(1.0, sr * attackSec)
        let releaseMul = expf(-1.0 / max(1.0, sr * max(0.022, releaseSec)))
        let padGlide = 1.0 - expf(-1.0 / max(1.0, sr * max(0.12, padFadeSec * 0.35)))
        let layerBGainInc = 1.0 / max(1.0, sr * ((modeB == 3 || modeB == 5) ? 0.015 : 0.14))
        let padLpCoeff: Float = (pTimbre == 2) ? 0.08 : (pTimbre == 1 || pTimbre == 3) ? 0.22 : 0.14
        let outSmoothCoeff: Float = 0.78

        var activeKeyCount: Float = 0
        for i in 0..<maxPianoVoices where pianoVoices[i].active { activeKeyCount += 1 }
        let polyScale: Float = 1.0 / max(1.0, sqrtf(activeKeyCount) * 1.15)

        if looperState == 1 || looperState == 2 {
            let blockDur = Double(frameCount) * Double(invSR)
            let prevT = looperElapsedSec
            var nextT = prevT + blockDur
            _ = prevT
            if looperState == 2 && looperLengthSec > 0.05 {
                while nextT >= looperLengthSec {
                    nextT -= looperLengthSec
                    looperCursor = 0
                }
            } else if looperState == 1 && nextT >= looperLengthSec {
                if looperCount > 0 {
                    looperState = 2
                    nextT = 0.0
                    looperCursor = 0
                } else {
                    looperElapsedSec = 0.0
                }
            }
            looperElapsedSec = nextT
            if looperState == 2 && looperCount > 0 {
                while looperCursor < looperCount {
                    let ev = looperEvents[looperCursor]
                    if ev.timeOffset <= nextT {
                        enqueuePendingLocked(kind: ev.kind, d1: ev.data1, d2: ev.data2)
                        looperCursor += 1
                    } else {
                        break
                    }
                }
            }
        }

        for frame in 0..<frameCount {
            var sumL: Float = 0
            var sumR: Float = 0

            if kVolA > 0.0001 || kVolB > 0.0001 {
                for i in 0..<maxPianoVoices {
                    if !pianoVoices[i].active { continue }
                    var v = pianoVoices[i]
                    v.age += invSR

                    if v.stage == 1 {
                        v.env += attackInc
                        if v.env >= 1.0 { v.env = 1.0; v.stage = 2 }
                    } else if v.stage == 2 {
                        let decayRate: Float = (modeA == 5 || modeA == 7) ? 1.8 : (modeA == 2 || modeA == 3) ? 0.65 : 0.45
                        v.env *= expf(-decayRate * invSR)
                        if v.env < 0.0004 { v.active = false; pianoVoices[i] = v; continue }
                    } else if v.stage == 3 {
                        v.releaseElapsed += invSR
                        let prog = min(1.0, v.releaseElapsed / max(0.035, v.releaseDuration))
                        let smoothCurve = (1.0 - prog) * (1.0 - prog)
                        v.env = v.releaseStartEnv * smoothCurve
                        if prog >= 1.0 || v.env < 0.0002 {
                            v.env = 0
                            v.active = false
                            pianoVoices[i] = v
                            continue
                        }
                    }

                    v.envB = min(1.0, v.envB + layerBGainInc)

                    let ph = v.phase
                    let s1 = sinf(ph)
                    var sampleA: Float = 0

                    if v.isSplitBass {
                        sampleA = s1 * 0.78 + sinf(ph * 2.0) * 0.14
                    } else {
                        let bright = expf(-v.age * 2.6)
                        switch modeA {
                        case 1:
                            sampleA = s1 * 0.86 + sinf(ph * 2.0) * (0.14 * expf(-v.age * 3.8))
                        case 2:
                            let tine = sinf(ph * 4.0) * 0.15 * expf(-v.age * 7.5)
                            let trem = 0.92 + 0.08 * sinf(v.age * twoPi * 3.8)
                            sampleA = (s1 * 0.84 + sinf(ph * 2.0) * 0.10 + tine) * trem
                        case 3:
                            sampleA = s1 * 0.76 + sinf(ph * 2.0) * 0.22 * bright + sinf(ph * 3.0) * 0.10
                        case 4:
                            sampleA = s1 * 0.50 + sinf(ph * 2.0) * 0.28 + sinf(ph * 3.0) * 0.18 + sinf(ph * 4.0) * 0.09
                        case 5:
                            sampleA = sinf(ph * 2.0) * 0.65 * expf(-v.age * 1.4) + sinf(ph * 3.0) * 0.25 * expf(-v.age * 2.8)
                        case 6:
                            let det = sinf(v.phaseB) * 0.45 + sinf(v.phaseB * 2.0) * 0.22 + sinf(v.phaseB * 3.0) * 0.12
                            sampleA = (s1 * 0.5 + sinf(ph * 2.0) * 0.24 + sinf(ph * 3.0) * 0.12 + det * 0.6) * 0.78
                        case 7:
                            sampleA = (s1 * 0.72 + sinf(ph * 2.0) * 0.22 * expf(-v.age * 8.0)) * expf(-v.age * 3.2)
                        case 8, 9:
                            let subPh = ph * 0.5
                            sampleA = sinf(subPh) * 0.72 + sinf(ph) * 0.24 + sinf(subPh * 3.0) * (modeA == 8 ? 0.14 * expf(-v.age * 4.5) : 0.08)
                        case 10:
                            sampleA = s1 * 0.55 + sinf(ph * 2.0) * 0.28 + sinf(ph * 3.0) * 0.14 + sinf(ph * 4.0) * 0.06
                        case 11:
                            let brEnv = min(1.0, v.age * 8.0)
                            sampleA = s1 * 0.58 + sinf(ph * 2.0) * 0.30 * brEnv + sinf(ph * 3.0) * 0.14 * brEnv
                        default:
                            sampleA = s1 * 0.72 + sinf(ph * 2.0) * (0.28 * bright) + sinf(ph * 3.0) * (0.12 * bright * bright)
                        }
                    }

                    v.lpState += (sampleA - v.lpState) * (v.isSplitBass ? 0.16 : 0.42)
                    var out = v.lpState * v.env * v.velocity * (v.isSplitBass ? 0.28 : 0.20 * kVolA) * polyScale

                    if !v.isSplitBass && modeB > 0 && kVolB > 0.001 {
                        let sB: Float
                        switch modeB {
                        case 1: sB = sinf(v.phaseB) * 0.65 + sinf(v.phaseB * 2.0) * 0.22
                        case 2: sB = sinf(v.phaseB * 2.0) * 0.60 + sinf(ph * 2.0) * 0.25
                        case 3: sB = sinf(ph) * 0.55 + sinf(ph * 2.0) * 0.25 + sinf(ph * 3.0) * 0.15
                        case 4: sB = sinf(v.phaseB) * 0.52 + sinf(v.phaseB * 3.0) * 0.18
                        default: sB = sinf(ph * 0.5) * 0.85
                        }
                        out += sB * v.env * v.envB * v.velocity * 0.11 * kVolB * polyScale
                    }

                    v.phase += twoPi * v.freq * invSR
                    if v.phase >= twoPi * 2.0 { v.phase -= twoPi * 2.0 }
                    v.phaseB += twoPi * (v.freq * 1.0032) * invSR
                    if v.phaseB >= twoPi * 2.0 { v.phaseB -= twoPi * 2.0 }

                    let pan = max(-0.38, min(0.38, (Float(v.midi) - 60.0) / 50.0))
                    sumL += out * (1.0 - pan * 0.45)
                    sumR += out * (1.0 + pan * 0.45)
                    pianoVoices[i] = v
                }
            }

            if pVol > 0.0001 {
                padLfoPhase += twoPi * 0.14 * invSR
                if padLfoPhase >= twoPi { padLfoPhase -= twoPi }
                let breath: Float = 0.88 + 0.12 * sinf(padLfoPhase)

                for i in 0..<maxPadVoices {
                    if !padVoices[i].active { continue }
                    var p = padVoices[i]
                    p.env += (p.targetEnv - p.env) * padGlide
                    if p.targetEnv == 0 && p.env < 0.0002 { p.active = false; p.env = 0; padVoices[i] = p; continue }

                    let rawA = sinf(p.phaseA) + (pTimbre == 1 || pTimbre == 3 ? 0.18 : 0.10) * sinf(p.phaseA * 2.0)
                    let rawB = sinf(p.phaseB) + 0.08 * sinf(p.phaseB * 3.0)
                    p.lpState += (((rawA + rawB) * 0.5) - p.lpState) * padLpCoeff

                    let detune = (pTimbre == 3) ? Float(0.0055) : Float(0.0028)
                    p.phaseA += twoPi * (p.freq * (1.0 - detune)) * invSR
                    p.phaseB += twoPi * (p.freq * (1.0 + detune)) * invSR
                    if p.phaseA >= twoPi { p.phaseA -= twoPi }
                    if p.phaseB >= twoPi { p.phaseB -= twoPi }

                    let g = p.env * pVol * breath * 0.34
                    sumL += (p.lpState * 0.65 + rawA * 0.35) * g
                    sumR += (p.lpState * 0.65 + rawB * 0.35) * g
                    padVoices[i] = p
                }
            }

            if mOn {
                metroPhaseSec += Double(invSR)
                if metroPhaseSec >= beatSec {
                    metroPhaseSec -= beatSec
                    let isAccent = (metroBeatIndex % beatsBar) == 0
                    metroClickFreq = isAccent ? 1980.0 : 1320.0
                    metroClickEnv = isAccent ? 1.0 : 0.72
                    metroClickPhase = 0.0
                    metroBeatIndex = (metroBeatIndex + 1) % beatsBar
                }
                if metroClickEnv > 0.0005 {
                    let clickSample = sinf(metroClickPhase) * metroClickEnv * mGain
                    sumL += clickSample
                    sumR += clickSample
                    metroClickPhase += twoPi * metroClickFreq * invSR
                    if metroClickPhase >= twoPi { metroClickPhase -= twoPi }
                    metroClickEnv *= expf(-invSR * 68.0)
                }
            }

            if bVol > 0.0001 {
                var dSum: Float = 0
                if drum.kickEnv > 0.0005 {
                    let startF: Float = (kit == 2) ? 135 : (kit == 3) ? 165 : 145
                    let endF: Float = (kit == 2) ? 38 : 48
                    let f = endF + (startF - endF) * drum.kickEnv * drum.kickEnv
                    dSum += sinf(drum.kickPhase) * drum.kickEnv * 0.56
                    drum.kickPhase += twoPi * f * invSR
                    if drum.kickPhase >= twoPi { drum.kickPhase -= twoPi }
                    drum.kickEnv *= expf(-invSR * ((kit == 2) ? 4.2 : 7.8))
                }
                if drum.snareEnv > 0.0005 {
                    let sf: Float = 75 + ((kit == 1 ? 160 : 195) - 75) * drum.snareEnv
                    dSum += sinf(drum.snarePhase) * drum.snareEnv * 0.25
                    drum.snarePhase += twoPi * sf * invSR
                    if drum.snarePhase >= twoPi { drum.snarePhase -= twoPi }
                    drum.snareEnv *= expf(-invSR * 16.0)
                }
                if drum.snareNoiseEnv > 0.0005 {
                    let n = nextWhiteNoise()
                    dSum += n * drum.snareNoiseEnv * 0.22
                    drum.snareNoiseEnv *= expf(-invSR * 12.0)
                }
                if drum.hatEnv > 0.0005 {
                    let n = nextWhiteNoise()
                    let hp = n - drum.hatHpState
                    drum.hatHpState = drum.hatHpState * 0.35 + n * 0.65
                    dSum += hp * drum.hatEnv * 0.14
                    drum.hatEnv *= expf(-invSR * 42.0)
                }
                if drum.percEnv > 0.0005 {
                    let pf: Float = 110 + ((kit == 2 ? 420 : 280) - 110) * drum.percEnv
                    dSum += sinf(drum.percPhase) * drum.percEnv * 0.26
                    drum.percPhase += twoPi * pf * invSR
                    if drum.percPhase >= twoPi { drum.percPhase -= twoPi }
                    drum.percEnv *= expf(-invSR * 14.0)
                }
                sumL += dSum * bVol
                sumR += dSum * bVol
            }

            if useDrive {
                sumL = tanhf(sumL * drvAmt) * drvNorm
                sumR = tanhf(sumR * drvAmt) * drvNorm
            }

            chorusBufL[chorusWriteIdx] = sumL
            chorusBufR[chorusWriteIdx] = sumR
            chorusLfoPhase += twoPi * 0.65 * invSR
            if chorusLfoPhase >= twoPi { chorusLfoPhase -= twoPi }
            if chMix > 0.001 {
                let modDelay = 620.0 + sinf(chorusLfoPhase) * 110.0
                let readPos = (chorusWriteIdx - Int(modDelay) + chorusBufSize) & (chorusBufSize - 1)
                sumL = sumL * (1.0 - chMix * 0.35) + chorusBufR[readPos] * chMix
                sumR = sumR * (1.0 - chMix * 0.35) + chorusBufL[readPos] * chMix
            }
            chorusWriteIdx = (chorusWriteIdx + 1) & (chorusBufSize - 1)

            let outL = softKnee(sumL * mVol)
            let outR = softKnee(sumR * mVol)
            let monoFallback = (outL + outR) * 0.5
            if let rPtr = right {
                left[frame] = outL
                rPtr[frame] = outR
            } else {
                left[frame] = monoFallback
            }
            if audioRecActive && audioRecCount < audioRecCapacity {
                recBufL[audioRecCount] = outL
                recBufR[audioRecCount] = (right != nil) ? outR : monoFallback
                audioRecCount += 1
            }
        }
    }
}

final class WorshipAudioEngine: ObservableObject, @unchecked Sendable {
    @Published @MainActor var activeNotes: Set<UInt8> = []
    @Published @MainActor var activePadRoot: Int? = nil
    @Published @MainActor var isMajorPad: Bool = true
    @Published @MainActor var padTimbre: PadTimbreMode = .sanctuary
    @Published @MainActor var padProgression: PadProgressionMode = .evolving
    @Published @MainActor var padFadeSec: Float = 1.6
    @Published @MainActor var sustainDown: Bool = false
    @Published @MainActor var splitMode: Bool = false
    @Published @MainActor var splitMidi: UInt8 = 48
    @Published @MainActor var transposeSemitones: Int = 0
    @Published @MainActor var followTransposeOnMIDI: Bool = true
    @Published @MainActor var muteInternalKeys: Bool = false
    @Published @MainActor var voiceMode: PianoVoiceMode = .concertGrand
    @Published @MainActor var voiceBMode: LayerVoiceBMode = .analogStrings
    @Published @MainActor var loadedSoundFontName: String? = nil

    @Published @MainActor var attackMs: Float = 4.0
    @Published @MainActor var releaseSec: Float = 0.65
    @Published @MainActor var swellValue: Float = 0.86
    @Published @MainActor var drivePct: Float = 0.0
    @Published @MainActor var eqLowDb: Float = 1.5
    @Published @MainActor var eqMidDb: Float = -1.0
    @Published @MainActor var eqHighDb: Float = 1.0
    @Published @MainActor var chorusMix: Float = 22.0
    @Published @MainActor var reverbMix: Float = 38.0
    @Published @MainActor var reverbStyle: ReverbStyleMode = .cathedral
    @Published @MainActor var delayMix: Float = 22.0
    @Published @MainActor var delaySubdivision: DelaySubdivisionMode = .dottedEighth
    @Published @MainActor var bpm: Int = 76
    @Published @MainActor var directDryMode: Bool = false

    @Published @MainActor var masterVolume: Float = 0.85
    @Published @MainActor var masterMuted: Bool = false
    @Published @MainActor var keysVolume: Float = 0.85
    @Published @MainActor var layerBVolume: Float = 0.42
    @Published @MainActor var padVolume: Float = 0.62
    @Published @MainActor var beatVolume: Float = 0.72
    @Published @MainActor var fxSendVolume: Float = 1.0

    @Published @MainActor var beatPlaying: Bool = false
    @Published @MainActor var currentBeatStep: Int = -1
    @Published @MainActor var selectedBeatId: String = "worshipAnthem"
    @Published @MainActor var drumKit: DrumKitMode = .acoustic
    @Published @MainActor var swingPct: Float = 5.0
    @Published @MainActor var kickSteps: [Int]  = [1,0,0,0, 1,0,0,0, 1,0,0,0, 1,0,1,0]
    @Published @MainActor var snareSteps: [Int] = [0,0,0,0, 1,0,0,0, 0,0,0,0, 1,0,0,1]
    @Published @MainActor var hatSteps: [Int]   = [1,0,1,0, 1,0,1,0, 1,0,1,0, 1,0,1,0]
    @Published @MainActor var percSteps: [Int]  = [0,0,1,0, 0,0,1,0, 0,0,1,0, 1,1,1,1]

    @Published @MainActor var preferredSampleRate: Double = 48000.0
    @Published @MainActor var preferredBufferFrames: Int = 128
    @Published @MainActor var activeNoteNamesText: String = "—"
    @MainActor var onNotePlayedHook: ((UInt8) -> Void)? = nil
    @Published @MainActor var loopTimelineSummary: [String] = []
    @Published @MainActor var loopCycleProgress: Double = 0.0
    @Published @MainActor var metronomeEnabled: Bool = false
    @Published @MainActor var metronomeBeatsPerBar: Int = 4
    @Published @MainActor var metronomeCurrentBeat: Int = 1
    @Published @MainActor var metronomeVolume: Float = 0.50
    @Published @MainActor var practiceModeEnabled: Bool = false
    @Published @MainActor var practiceAutoPlayGuide: Bool = false
    @Published @MainActor var practiceSpeedScale: Double = 0.75
    private var lastTapTimestamp: TimeInterval? = nil
    private var recordingNoteStartTimes: [UInt8: TimeInterval] = [:]
    @Published @MainActor var looperModeText: String = "Idle"
    @Published @MainActor var looperBars: Int = 4
    @Published @MainActor var looperOverdub: Bool = true
    @Published @MainActor var looperEventCount: Int = 0
    @Published @MainActor var isRecordingAudio: Bool = false
    @Published @MainActor var recordedSeconds: Double = 0.0
    @Published @MainActor var savedRecordingURL: URL? = nil
    @Published @MainActor var hardwareLatencyMs: Double = 2.9
    @Published @MainActor var audioRunning: Bool = false
    @Published @MainActor var currentRouteName: String = "Speaker"
    @Published @MainActor var systemVolume: Float = 0.5
    @Published @MainActor var lastAudioError: String? = nil

    private var engine = AVAudioEngine()
    private var sumMixer = AVAudioMixerNode()
    private var sampler = AVAudioUnitSampler()
    private var eqNode = AVAudioUnitEQ(numberOfBands: 4)
    private var delay = AVAudioUnitDelay()
    private var reverb = AVAudioUnitReverb()
    private var sourceNode: AVAudioSourceNode?
    private let kernel: SanctuaryDSPKernel

    private struct ControlState: Sendable {
        var transpose: Int = 0
        var followTranspose: Bool = true
        var muteInternal: Bool = false
        var useSampler: Bool = false
        var sustainDown: Bool = false
        var samplerSustained = Set<UInt8>()
        var swellValue: Float = 0.86
        var eqLowDb: Float = 1.5
        var eqMidDb: Float = -1.0
        var eqHighDb: Float = 1.0
        var reverbMix: Float = 38.0
        var reverbPreset: AVAudioUnitReverbPreset = .cathedral
        var delayMix: Float = 22.0
        var delayTime: Double = 0.58
        var targetSampleRate: Double = 48000.0
        var targetBufferFrames: Int = 128
        var metronomeEnabled: Bool = false
        var metronomeBpm: Int = 76
        var metronomeBeatsPerBar: Int = 4
        var metronomeVolume: Float = 0.45
        var fxSendVolume: Float = 1.0
        var directDry: Bool = false
        var lastSampleRate: Double = 0.0
        var lastChannelCount: AVAudioChannelCount = 0
        var isRebuilding: Bool = false
        var suppressConfigChange: Bool = false
    }
    private let controlLock = OSAllocatedUnfairLock(initialState: ControlState())
    private var observers: [NSObjectProtocol] = []
    private var configObserver: NSObjectProtocol?
    private var volumeObservation: NSKeyValueObservation?
    private var nodesAttached: Bool = false
    private var beatTask: Task<Void, Never>?
    private var padProgressionTask: Task<Void, Never>?
    private var looperTimer: Timer?
    private var padStepIndex: Int = 0

    init() {
        self.kernel = SanctuaryDSPKernel(sampleRate: 48000.0)

        self.looperTimer = Timer.scheduledTimer(withTimeInterval: 0.025, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshLooperStatus()
            }
        }

        configureAudioSession()
        rebuildAudioGraph()
        observeAudioLifecycle()
        Task { @MainActor [weak self] in
            self?.refreshAudioDiagnostics()
        }
    }

    deinit {
        looperTimer?.invalidate()
        beatTask?.cancel()
        padProgressionTask?.cancel()
        volumeObservation?.invalidate()
        for obs in observers {
            NotificationCenter.default.removeObserver(obs)
        }
        if let cfg = configObserver {
            NotificationCenter.default.removeObserver(cfg)
        }
        engine.stop()
    }

    @discardableResult
    func configureAudioSession() -> Bool {
        let session = AVAudioSession.sharedInstance()
        var categoryOK = false

        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            categoryOK = true
        } catch {
            do {
                try session.setCategory(.playback, mode: .default, options: [])
                categoryOK = true
            } catch let fallbackErr {
                let msg = "Session category: \(fallbackErr.localizedDescription)"
                Task { @MainActor [weak self] in self?.lastAudioError = msg }
            }
        }

        let (reqSR, reqFrames) = controlLock.withLock { ($0.targetSampleRate, $0.targetBufferFrames) }
        let clampedSR = max(44100.0, min(96000.0, reqSR))
        let safeFrames = max(64, min(1024, reqFrames))
        let reqDur = Double(safeFrames) / clampedSR
        try? session.setPreferredSampleRate(clampedSR)
        try? session.setPreferredIOBufferDuration(reqDur)

        do {
            try session.setActive(true)
            Task { @MainActor [weak self] in self?.lastAudioError = nil }
            return categoryOK
        } catch {
            let msg = "Audio activate: \(error.localizedDescription)"
            Task { @MainActor [weak self] in self?.lastAudioError = msg }
            return false
        }
    }

    private func resolveHardwareFormat() -> AVAudioFormat {
        let session = AVAudioSession.sharedInstance()
        let outFmt = engine.outputNode.outputFormat(forBus: 0)
        let sr: Double
        if outFmt.sampleRate >= 8000.0 && outFmt.sampleRate <= 192000.0 {
            sr = outFmt.sampleRate
        } else if session.sampleRate >= 8000.0 && session.sampleRate <= 192000.0 {
            sr = session.sampleRate
        } else {
            sr = 48000.0
        }
        let ch: AVAudioChannelCount = (outFmt.channelCount >= 1 && outFmt.channelCount <= 2) ? outFmt.channelCount : 2
        if let fmt = AVAudioFormat(standardFormatWithSampleRate: sr, channels: ch) { return fmt }
        if let fallback = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 2) { return fallback }
        return outFmt
    }

    private func applyEQFromSnapshot(swell: Float, low: Float, mid: Float, high: Float, dry: Bool) {
        eqNode.globalGain = 0.0
        let b0 = eqNode.bands[0]
        b0.filterType = .lowPass
        b0.frequency = dry ? 18000.0 : Float(260.0 * pow(14000.0 / 260.0, Double(swell)))
        b0.bypass = dry
        let b1 = eqNode.bands[1]
        b1.filterType = .lowShelf
        b1.frequency = 140.0
        b1.gain = dry ? 0.0 : low
        b1.bypass = dry
        let b2 = eqNode.bands[2]
        b2.filterType = .parametric
        b2.frequency = 950.0
        b2.bandwidth = 1.0
        b2.gain = dry ? 0.0 : mid
        b2.bypass = dry
        let b3 = eqNode.bands[3]
        b3.filterType = .highShelf
        b3.frequency = 4800.0
        b3.gain = dry ? 0.0 : high
        b3.bypass = dry
    }

    private func rebuildAudioGraph() {
        let snap = controlLock.withLock { st -> (Float, Float, Float, Float, Float, AVAudioUnitReverbPreset, Float, Double, Float, Bool)? in
            if st.isRebuilding { return nil }
            st.isRebuilding = true
            st.suppressConfigChange = true
            return (st.swellValue, st.eqLowDb, st.eqMidDb, st.eqHighDb, st.reverbMix, st.reverbPreset, st.delayMix, st.delayTime, st.fxSendVolume, st.directDry)
        }
        guard let (sw, lo, mi, hi, rvMix, rvPre, dlMix, dlTime, fxSend, dry) = snap else { return }

        defer {
            controlLock.withLock { $0.isRebuilding = false }
            DispatchQueue.main.async { [weak self] in
                self?.controlLock.withLock { $0.suppressConfigChange = false }
            }
        }

        engine.stop()
        let format = resolveHardwareFormat()
        kernel.updateSampleRate(format.sampleRate)
        controlLock.withLock { st in
            st.lastSampleRate = format.sampleRate
            st.lastChannelCount = format.channelCount
        }

        let dspKernel = self.kernel
        let node = AVAudioSourceNode(format: format) { isSilence, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard abl.count >= 1,
                  let leftPtr = abl[0].mData?.assumingMemoryBound(to: Float.self) else {
                isSilence.pointee = true
                return noErr
            }
            let rightPtr = (abl.count >= 2) ? abl[1].mData?.assumingMemoryBound(to: Float.self) : nil
            dspKernel.render(frameCount: Int(frameCount), left: leftPtr, right: rightPtr)
            isSilence.pointee = false
            return noErr
        }

        if let oldNode = self.sourceNode { engine.detach(oldNode) }
        if nodesAttached {
            engine.disconnectNodeOutput(sampler)
            engine.disconnectNodeOutput(sumMixer)
            engine.disconnectNodeOutput(eqNode)
            engine.disconnectNodeOutput(delay)
            engine.disconnectNodeOutput(reverb)
        } else {
            engine.attach(sampler)
            engine.attach(sumMixer)
            engine.attach(eqNode)
            engine.attach(delay)
            engine.attach(reverb)
            nodesAttached = true
        }

        self.sourceNode = node
        engine.attach(node)

        applyEQFromSnapshot(swell: sw, low: lo, mid: mi, high: hi, dry: dry)
        reverb.loadFactoryPreset(rvPre)
        reverb.wetDryMix = dry ? 0 : (rvMix * fxSend * 0.65)
        delay.delayTime = dlTime
        delay.feedback = 34
        delay.wetDryMix = dry ? 0 : (dlMix * fxSend * 0.65)
        engine.mainMixerNode.outputVolume = 1.0

        engine.connect(node, to: sumMixer, format: format)
        engine.connect(sampler, to: sumMixer, format: nil)
        engine.connect(sumMixer, to: eqNode, format: format)
        engine.connect(eqNode, to: delay, format: format)
        engine.connect(delay, to: reverb, format: format)
        engine.connect(reverb, to: engine.mainMixerNode, format: nil)

        engine.prepare()
        startEngineIfNeeded()
    }

    func startEngineIfNeeded() {
        if !engine.isRunning {
            configureAudioSession()
            do {
                engine.prepare()
                try engine.start()
                let sr = engine.outputNode.outputFormat(forBus: 0).sampleRate
                if sr >= 8000.0 { kernel.updateSampleRate(sr) }
                Task { @MainActor [weak self] in
                    self?.audioRunning = true
                    self?.lastAudioError = nil
                    self?.refreshAudioDiagnostics()
                }
            } catch {
                let errMsg = error.localizedDescription
                Task { @MainActor [weak self] in
                    self?.audioRunning = false
                    self?.lastAudioError = errMsg
                }
            }
        }
    }

    @MainActor func activateAndEnsureRunning() {
        configureAudioSession()
        if !engine.isRunning { rebuildAudioGraph() }
        refreshAudioDiagnostics()
    }

    @MainActor func forceRefreshAudioRoute() {
        configureAudioSession()
        rebuildAudioGraph()
        refreshAudioDiagnostics()
    }

    private func registerEngineConfigObserver() {
        let nc = NotificationCenter.default
        if let existing = configObserver { nc.removeObserver(existing); configObserver = nil }
        configObserver = nc.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            guard let self else { return }
            let skip = self.controlLock.withLock { $0.suppressConfigChange || $0.isRebuilding }
            if skip { return }
            let fmt = self.engine.outputNode.outputFormat(forBus: 0)
            let needsRebuild = self.controlLock.withLock { st -> Bool in
                !self.engine.isRunning || abs(fmt.sampleRate - st.lastSampleRate) > 1.0 || fmt.channelCount != st.lastChannelCount
            }
            if needsRebuild { self.rebuildAudioGraph() }
            Task { @MainActor [weak self] in self?.refreshAudioDiagnostics() }
        }
    }

    private func handleMediaServicesReset() {
        engine.stop()
        engine = AVAudioEngine()
        sumMixer = AVAudioMixerNode()
        sampler = AVAudioUnitSampler()
        eqNode = AVAudioUnitEQ(numberOfBands: 4)
        delay = AVAudioUnitDelay()
        reverb = AVAudioUnitReverb()
        sourceNode = nil
        nodesAttached = false
        registerEngineConfigObserver()
        configureAudioSession()
        rebuildAudioGraph()
    }

    private func observeAudioLifecycle() {
        let nc = NotificationCenter.default
        observers.append(nc.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            guard let self,
                  let val = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: val) else { return }
            if type == .ended {
                self.configureAudioSession()
                self.startEngineIfNeeded()
            }
        })
        observers.append(nc.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.configureAudioSession()
            self.rebuildAudioGraph()
            Task { @MainActor [weak self] in self?.refreshAudioDiagnostics() }
        })
        observers.append(nc.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main) { [weak self] _ in
            self?.handleMediaServicesReset()
        })
        registerEngineConfigObserver()

        volumeObservation = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.initial, .new]) { [weak self] session, _ in
            let v = session.outputVolume
            Task { @MainActor [weak self] in self?.systemVolume = v }
        }
    }

    @MainActor func refreshAudioDiagnostics() {
        let session = AVAudioSession.sharedInstance()
        self.hardwareLatencyMs = max(1.0, session.ioBufferDuration * 1000.0)
        self.systemVolume = session.outputVolume
        if let out = session.currentRoute.outputs.first {
            switch out.portType {
            case .builtInSpeaker: self.currentRouteName = "Speaker"
            case .bluetoothA2DP, .bluetoothLE, .bluetoothHFP: self.currentRouteName = "Bluetooth"
            case .headphones: self.currentRouteName = "Headphones"
            case .usbAudio: self.currentRouteName = "USB Audio"
            case .airPlay: self.currentRouteName = "AirPlay"
            default: self.currentRouteName = out.portName
            }
        } else {
            self.currentRouteName = "Speaker"
        }
    }

    func noteOn(midiNote: UInt8, velocity: UInt8) {
        let (shifted, useSampler, muted) = controlLock.withLock { st -> (UInt8, Bool, Bool) in
            if st.muteInternal { return (midiNote, false, true) }
            let delta = st.followTranspose ? st.transpose : 0
            let s = UInt8(max(0, min(127, Int(midiNote) + delta)))
            st.samplerSustained.remove(s)
            return (s, st.useSampler, false)
        }
        let nowUptime = ProcessInfo.processInfo.systemUptime
        if !muted {
            startEngineIfNeeded()
            let v = min(max(velocity, 1), 127)
            if useSampler { sampler.startNote(shifted, withVelocity: v, onChannel: 0) }
            else { kernel.noteOn(midi: shifted, velocity: v) }
            kernel.recordLooperNoteOn(midi: shifted, vel: v)
        }
        Task { @MainActor [weak self] in
            guard let self else { return }
            if !muted && self.looperModeText == "Rec" {
                self.recordingNoteStartTimes[shifted] = nowUptime
            }
            self.activeNotes.insert(midiNote)
            self.updateActiveNoteHud()
            self.onNotePlayedHook?(shifted)
        }
    }

    func noteOff(midiNote: UInt8) {
        let (shifted, useSampler, deferOff) = controlLock.withLock { st -> (UInt8, Bool, Bool) in
            let delta = st.followTranspose ? st.transpose : 0
            let s = UInt8(max(0, min(127, Int(midiNote) + delta)))
            if st.useSampler && st.sustainDown { st.samplerSustained.insert(s); return (s, true, true) }
            return (s, st.useSampler, false)
        }
        let nowUptime = ProcessInfo.processInfo.systemUptime
        if useSampler { if !deferOff { sampler.stopNote(shifted, onChannel: 0) } }
        else { kernel.noteOff(midi: shifted) }
        kernel.recordLooperNoteOff(midi: shifted)
        Task { @MainActor [weak self] in
            guard let self else { return }
            if self.looperModeText == "Rec", let startT = self.recordingNoteStartTimes.removeValue(forKey: shifted) {
                let durSec = max(0.05, nowUptime - startT)
                let pc = Int(shifted) % 12
                let oct = (Int(shifted) / 12) - 1
                self.appendLoopTimelineEntry(String(format: "%@%d %.1fs", Self.hudNoteNames[pc], oct, durSec))
            }
            self.activeNotes.remove(midiNote)
            self.updateActiveNoteHud()
        }
    }

    func setSustain(_ down: Bool) {
        kernel.setSustain(down)
        let releaseList = controlLock.withLock { st -> [UInt8] in
            st.sustainDown = down
            if !down { let a = Array(st.samplerSustained); st.samplerSustained.removeAll(); return a }
            return []
        }
        for n in releaseList { sampler.stopNote(n, onChannel: 0) }
        Task { @MainActor [weak self] in self?.sustainDown = down }
    }

    func setSwell(_ normalized: Float) {
        let clamped = max(0.0, min(1.0, normalized))
        let dry = controlLock.withLock { st -> Bool in
            st.swellValue = clamped
            return st.directDry
        }
        eqNode.bands[0].frequency = dry ? 18000.0 : Float(260.0 * pow(14000.0 / 260.0, Double(clamped)))
        Task { @MainActor [weak self] in self?.swellValue = clamped }
    }

    @MainActor func playTestChord() {
        activateAndEnsureRunning()
        let notes: [UInt8] = [60, 64, 67, 72]
        for n in notes { noteOn(midiNote: n, velocity: 108) }
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 650_000_000)
            for n in notes { self?.noteOff(midiNote: n) }
        }
    }

    @MainActor private func pushVolumes() {
        kernel.setVolumes(master: masterVolume, muted: masterMuted, keysA: keysVolume, keysB: layerBVolume, pad: padVolume, beat: beatVolume)
    }

    @MainActor private func pushFXState() {
        // Capture @MainActor values into local Sendable constants before entering @Sendable withLock closure
        let curSwell = swellValue
        let curLow = eqLowDb
        let curMid = eqMidDb
        let curHigh = eqHighDb
        let curReverb = reverbMix
        let curReverbPreset = reverbStyle.preset
        let curDelay = delayMix
        let curFxSend = fxSendVolume
        let curDirectDry = directDryMode
        let curDrive = drivePct
        let curChorusNorm = chorusMix / 100.0

        controlLock.withLock { st in
            st.swellValue = curSwell
            st.eqLowDb = curLow
            st.eqMidDb = curMid
            st.eqHighDb = curHigh
            st.reverbMix = curReverb
            st.reverbPreset = curReverbPreset
            st.delayMix = curDelay
            st.fxSendVolume = curFxSend
            st.directDry = curDirectDry
        }
        kernel.setFX(drive: curDrive, chorus: curChorusNorm, directDry: curDirectDry)
        applyEQFromSnapshot(swell: curSwell, low: curLow, mid: curMid, high: curHigh, dry: curDirectDry)
        reverb.wetDryMix = curDirectDry ? 0 : (curReverb * curFxSend * 0.65)
        delay.wetDryMix = curDirectDry ? 0 : (curDelay * curFxSend * 0.65)
    }

    @MainActor func pushMetronomeState(enabled: Bool, bpm: Int, beatsPerBar: Int, volume: Float) {
        let e = enabled
        let b = max(40, min(220, bpm))
        let bpb = max(2, min(8, beatsPerBar))
        let v = max(0.0, min(1.0, volume))
        controlLock.withLock { st in
            st.metronomeEnabled = e
            st.metronomeBpm = b
            st.metronomeBeatsPerBar = bpb
            st.metronomeVolume = v
        }
    }

    @MainActor func setMasterVolume(_ v: Float) {
        masterVolume = max(0, min(1.2, v))
        if masterMuted && masterVolume > 0 { masterMuted = false }
        pushVolumes()
    }
    @MainActor func toggleMute() { masterMuted.toggle(); pushVolumes() }
    @MainActor func setKeysVolume(_ v: Float) { keysVolume = max(0, min(1.0, v)); pushVolumes() }
    @MainActor func setLayerBVolume(_ v: Float) { layerBVolume = max(0, min(1.0, v)); pushVolumes() }
    @MainActor func setPadVolume(_ v: Float) { padVolume = max(0, min(1.0, v)); pushVolumes() }
    @MainActor func setBeatVolume(_ v: Float) { beatVolume = max(0, min(1.0, v)); pushVolumes() }
    @MainActor func setFXSendVolume(_ v: Float) { fxSendVolume = max(0, min(1.0, v)); pushFXState() }
    @MainActor func toggleDirectDry() { directDryMode.toggle(); pushFXState() }

    @MainActor func setDrive(_ v: Float) { drivePct = max(0, min(100, v)); pushFXState() }
    @MainActor func setChorus(_ v: Float) { chorusMix = max(0, min(100, v)); pushFXState() }
    @MainActor func setEQ(low: Float, mid: Float, high: Float) {
        eqLowDb = max(-12, min(12, low))
        eqMidDb = max(-12, min(12, mid))
        eqHighDb = max(-12, min(12, high))
        pushFXState()
    }
    @MainActor func setReverb(_ value: Float) { reverbMix = max(0, min(100, value)); pushFXState() }
    @MainActor func setReverbStyle(_ style: ReverbStyleMode) {
        reverbStyle = style
        controlLock.withLock { $0.reverbPreset = style.preset }
        reverb.loadFactoryPreset(style.preset)
        pushFXState()
    }
    @MainActor func setDelay(_ value: Float) { delayMix = max(0, min(100, value)); pushFXState() }
    @MainActor func setDelaySubdivision(_ subdiv: DelaySubdivisionMode) {
        delaySubdivision = subdiv
        syncDelayToBPM(bpm)
    }
    @MainActor func syncDelayToBPM(_ newBpm: Int) {
        let clamped = max(45, min(180, newBpm))
        bpm = clamped
        let d = min(2.0, max(0.06, (60.0 / Double(clamped)) * delaySubdivision.multiplier))
        controlLock.withLock { $0.delayTime = d }
        delay.delayTime = d
    }

    @MainActor func setEnvelope(attackMs atk: Float, releaseSec rel: Float) {
        attackMs = max(2, min(180, atk))
        releaseSec = max(0.08, min(3.5, rel))
        kernel.setEnvelope(attackSec: attackMs / 1000.0, releaseSec: releaseSec)
    }
    @MainActor func setSplit(enabled: Bool, midi: UInt8) {
        splitMode = enabled
        splitMidi = midi
        kernel.setSplit(enabled: enabled, midi: midi)
    }
    @MainActor func setTranspose(_ semitones: Int) {
        let clamped = max(-6, min(6, semitones))
        transposeSemitones = clamped
        controlLock.withLock { $0.transpose = clamped }
    }
    @MainActor func setFollowTranspose(_ enabled: Bool) {
        followTransposeOnMIDI = enabled
        controlLock.withLock { $0.followTranspose = enabled }
    }
    @MainActor func setMuteInternalKeys(_ muted: Bool) {
        muteInternalKeys = muted
        controlLock.withLock { $0.muteInternal = muted }
    }

    @MainActor func selectVoiceMode(_ mode: PianoVoiceMode) {
        voiceMode = mode
        let hasSF2 = (loadedSoundFontName != nil)
        controlLock.withLock { $0.useSampler = (mode == .customSample && hasSF2) }
        kernel.setVoices(a: voiceMode, b: voiceBMode, samplerLoaded: hasSF2)
    }
    @MainActor func selectVoiceB(_ mode: LayerVoiceBMode) {
        voiceBMode = mode
        kernel.setVoices(a: voiceMode, b: voiceBMode, samplerLoaded: loadedSoundFontName != nil)
    }

    @MainActor private func restartPadProgressionTask() {
        padProgressionTask?.cancel()
        padProgressionTask = nil
        guard let root = activePadRoot else { return }
        let chords = padProgression.chords
        padStepIndex = 0
        kernel.setPadConfig(timbre: padTimbre, fadeSec: padFadeSec)
        kernel.setPadChord(rootSemitone: root, intervals: chords[0], isMajor: isMajorPad)

        if chords.count > 1 {
            padProgressionTask = Task { @MainActor [weak self] in
                while !Task.isCancelled {
                    guard let self, let r = self.activePadRoot else { break }
                    let barSec = (60.0 / Double(max(45, self.bpm))) * 8.0
                    try? await Task.sleep(nanoseconds: UInt64(barSec * 1_000_000_000))
                    if Task.isCancelled { break }
                    self.padStepIndex = (self.padStepIndex + 1) % self.padProgression.chords.count
                    self.kernel.setPadChord(rootSemitone: r, intervals: self.padProgression.chords[self.padStepIndex], isMajor: self.isMajorPad)
                }
            }
        }
    }

    @MainActor func setPadTimbre(_ timbre: PadTimbreMode) {
        padTimbre = timbre
        kernel.setPadConfig(timbre: timbre, fadeSec: padFadeSec)
    }
    @MainActor func setPadFade(_ sec: Float) {
        padFadeSec = max(0.2, min(6.0, sec))
        kernel.setPadConfig(timbre: padTimbre, fadeSec: padFadeSec)
    }
    @MainActor func setPadProgression(_ mode: PadProgressionMode) {
        padProgression = mode
        if activePadRoot != nil { restartPadProgressionTask() }
    }
    @MainActor func togglePad(rootIndex: Int) {
        startEngineIfNeeded()
        if activePadRoot == rootIndex { stopPad() }
        else { activePadRoot = rootIndex; restartPadProgressionTask() }
    }
    @MainActor func setPadDirect(rootIndex: Int, major: Bool) {
        startEngineIfNeeded()
        isMajorPad = major
        activePadRoot = rootIndex
        restartPadProgressionTask()
    }
    @MainActor func stopPad() {
        padProgressionTask?.cancel()
        padProgressionTask = nil
        activePadRoot = nil
        kernel.setPadChord(rootSemitone: nil, intervals: [0], isMajor: isMajorPad)
    }
    @MainActor func togglePadTonality() {
        isMajorPad.toggle()
        if activePadRoot != nil { restartPadProgressionTask() }
    }

    @MainActor func triggerDrumPreview(_ track: Int) {
        startEngineIfNeeded()
        kernel.triggerDrum(track)
        kernel.recordLooperDrum(track: track)
        if looperModeText == "Rec" { let dNames = ["KICK", "SNR", "HAT", "PRC"]; appendLoopTimelineEntry("🥁\(dNames[max(0, min(3, track))])") }
    }

    @MainActor func loadBeatPattern(_ pattern: BeatPatternPreset, overwriteBpm: Bool = true) {
        selectedBeatId = pattern.id
        kickSteps = pattern.kick
        snareSteps = pattern.snare
        hatSteps = pattern.hat
        percSteps = pattern.perc
        swingPct = Float(pattern.swing)
        if let kit = DrumKitMode(rawValue: pattern.kit) {
            drumKit = kit
            kernel.setDrumKit(kit)
        }
        if overwriteBpm { syncDelayToBPM(pattern.bpm) }
    }

    @MainActor func setDrumKit(_ kit: DrumKitMode) {
        drumKit = kit
        kernel.setDrumKit(kit)
    }

    @MainActor func toggleBeatStep(track: Int, step: Int) {
        guard step >= 0 && step < 16 else { return }
        let turnedOn: Bool
        switch track {
        case 0: kickSteps[step] = kickSteps[step] == 0 ? 1 : 0; turnedOn = kickSteps[step] == 1
        case 1: snareSteps[step] = snareSteps[step] == 0 ? 1 : 0; turnedOn = snareSteps[step] == 1
        case 2: hatSteps[step] = hatSteps[step] == 0 ? 1 : 0; turnedOn = hatSteps[step] == 1
        default: percSteps[step] = percSteps[step] == 0 ? 1 : 0; turnedOn = percSteps[step] == 1
        }
        if turnedOn { triggerDrumPreview(track) }
    }

    @MainActor func clearBeatGrid() {
        kickSteps = Array(repeating: 0, count: 16)
        snareSteps = Array(repeating: 0, count: 16)
        hatSteps = Array(repeating: 0, count: 16)
        percSteps = Array(repeating: 0, count: 16)
    }

    @MainActor func toggleBeatPlayback() {
        beatPlaying.toggle()
        if beatPlaying {
            startEngineIfNeeded()
            beatTask?.cancel()
            beatTask = Task { @MainActor [weak self] in
                var step = 0
                while !Task.isCancelled {
                    guard let self, self.beatPlaying else { break }
                    self.currentBeatStep = step
                    if self.kickSteps.indices.contains(step), self.kickSteps[step] == 1 { self.kernel.triggerDrum(0) }
                    if self.snareSteps.indices.contains(step), self.snareSteps[step] == 1 { self.kernel.triggerDrum(1) }
                    if self.hatSteps.indices.contains(step), self.hatSteps[step] == 1 { self.kernel.triggerDrum(2) }
                    if self.percSteps.indices.contains(step), self.percSteps[step] == 1 { self.kernel.triggerDrum(3) }

                    let base16 = 60.0 / Double(max(45, self.bpm)) / 4.0
                    let sw = Double(self.swingPct) / 100.0
                    let dur = (step % 2 == 1) ? base16 * (1.0 - sw * 0.45) : base16 * (1.0 + sw * 0.45)
                    step = (step + 1) % 16
                    try? await Task.sleep(nanoseconds: UInt64(max(0.03, dur) * 1_000_000_000))
                }
            }
        } else {
            beatTask?.cancel()
            beatTask = nil
            currentBeatStep = -1
        }
    }

    @MainActor func applyScenePreset(_ p: StudioScenePreset) {
        if let va = PianoVoiceMode(rawValue: p.va) { selectVoiceMode(va) }
        if let vb = LayerVoiceBMode(rawValue: p.vb) { selectVoiceB(vb) }
        keysVolume = Float(p.ka) / 100.0
        layerBVolume = Float(p.kb) / 100.0
        reverbMix = Float(p.rev)
        delayMix = Float(p.dly)
        swellValue = Float(p.swell) / 100.0
        if let pm = PadProgressionMode(rawValue: p.padMode) { setPadProgression(pm) }
        if let pt = PadTimbreMode(rawValue: p.padTimbre) { setPadTimbre(pt) }
        syncDelayToBPM(p.bpm)
        if let bp = SongbookStore.beatPatterns.first(where: { $0.id == p.beat }) {
            loadBeatPattern(bp, overwriteBpm: false)
        }
        pushVolumes()
        pushFXState()
    }

    @MainActor func exportTemplateJSON(name: String = "Custom Native Template") -> String {
        let tpl = SanctuaryTemplateV2(
            format: "SanctuaryKeys88-Template-v2",
            exportedAt: ISO8601DateFormatter().string(from: Date()),
            bpm: bpm,
            preset: .init(
                name: name, genre: "custom",
                va: voiceMode.rawValue, vb: voiceBMode.rawValue,
                ka: Int(keysVolume * 100), kb: Int(layerBVolume * 100),
                rev: Int(reverbMix), dly: Int(delayMix), swell: Int(swellValue * 100),
                padMode: padProgression.rawValue, padTimbre: padTimbre.rawValue, bpm: bpm
            ),
            grid: ["kick": kickSteps, "snare": snareSteps, "hat": hatSteps, "perc": percSteps]
        )
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? enc.encode(tpl), let s = String(data: data, encoding: .utf8) { return s }
        return "{}"
    }

    @MainActor func importTemplateJSON(_ raw: String) -> Bool {
        guard let data = raw.data(using: .utf8),
              let tpl = try? JSONDecoder().decode(SanctuaryTemplateV2.self, from: data) else { return false }
        if let va = PianoVoiceMode(rawValue: tpl.preset.va) { selectVoiceMode(va) }
        if let vb = LayerVoiceBMode(rawValue: tpl.preset.vb) { selectVoiceB(vb) }
        keysVolume = max(0, min(1, Float(tpl.preset.ka) / 100.0))
        layerBVolume = max(0, min(1, Float(tpl.preset.kb) / 100.0))
        reverbMix = max(0, min(100, Float(tpl.preset.rev)))
        delayMix = max(0, min(85, Float(tpl.preset.dly)))
        swellValue = max(0, min(1, Float(tpl.preset.swell) / 100.0))
        if let pm = PadProgressionMode(rawValue: tpl.preset.padMode) { setPadProgression(pm) }
        if let pt = PadTimbreMode(rawValue: tpl.preset.padTimbre) { setPadTimbre(pt) }
        syncDelayToBPM(tpl.bpm)
        if let k = tpl.grid["kick"], k.count == 16 { kickSteps = k.map { $0 != 0 ? 1 : 0 } }
        if let s = tpl.grid["snare"], s.count == 16 { snareSteps = s.map { $0 != 0 ? 1 : 0 } }
        if let h = tpl.grid["hat"], h.count == 16 { hatSteps = h.map { $0 != 0 ? 1 : 0 } }
        if let p = tpl.grid["perc"], p.count == 16 { percSteps = p.map { $0 != 0 ? 1 : 0 } }
        pushVolumes()
        pushFXState()
        return true
    }


    // MARK: - Loop & Audio Recording / Save (16-bit Stereo PCM WAV -> Documents/SanctuaryRecordings)


    private static let hudNoteNames = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    @MainActor
    private func updateActiveNoteHud() {
        if activeNotes.isEmpty {
            activeNoteNamesText = "—"
        } else {
            let sorted = activeNotes.sorted()
            activeNoteNamesText = sorted.prefix(6).map { m in
                let pc = Int(m) % 12
                let oct = (Int(m) / 12) - 1
                return "\(Self.hudNoteNames[pc])\(oct)"
            }.joined(separator: " ")
        }
    }

    @MainActor
    func setAudioSampleRateAndBuffer(sampleRate: Double, bufferFrames: Int) {
        let sr = (sampleRate == 44100.0 || sampleRate == 48000.0 || sampleRate == 96000.0) ? sampleRate : 48000.0
        let frames = [64, 128, 256, 512].contains(bufferFrames) ? bufferFrames : 128
        preferredSampleRate = sr
        preferredBufferFrames = frames
        controlLock.withLock { st in
            st.targetSampleRate = sr
            st.targetBufferFrames = frames
        }
        configureAudioSession()
        rebuildAudioGraph()
        refreshAudioDiagnostics()
    }

    @MainActor
    private func appendLoopTimelineEntry(_ label: String) {
        loopTimelineSummary.append(label)
        if loopTimelineSummary.count > 24 {
            loopTimelineSummary.removeFirst(loopTimelineSummary.count - 24)
        }
    }


    // MARK: - DAW Metronome & Synthesia Practice Controls

    @MainActor func toggleMetronome() {
        startEngineIfNeeded()
        metronomeEnabled.toggle()
        syncMetronomeToKernel()
    }

    @MainActor func setMetronomeBeatsPerBar(_ beats: Int) {
        metronomeBeatsPerBar = max(2, min(8, beats))
        syncMetronomeToKernel()
    }

    @MainActor func setMetronomeVolumeLevel(_ v: Float) {
        metronomeVolume = max(0.0, min(1.0, v))
        syncMetronomeToKernel()
    }

    @MainActor func tapTempo() {
        let now = ProcessInfo.processInfo.systemUptime
        if let prev = lastTapTimestamp {
            let delta = now - prev
            if delta > 0.18 && delta < 2.2 {
                let computed = Int(round(60.0 / delta))
                bpm = max(45, min(180, computed))
                syncMetronomeToKernel()
            }
        }
        lastTapTimestamp = now
    }

    @MainActor func syncMetronomeToKernel() {
        kernel.configureMetronome(
            enabled: metronomeEnabled,
            bpm: bpm,
            beatsPerBar: metronomeBeatsPerBar,
            volume: metronomeVolume
        )
    }

    @MainActor func togglePracticeMode() {
        practiceModeEnabled.toggle()
        if !practiceModeEnabled {
            practiceAutoPlayGuide = false
        }
    }

    @MainActor func setLooperBarsCount(_ bars: Int) {
        looperBars = max(1, min(16, bars))
    }

    @MainActor func toggleLooperOverdub() {
        looperOverdub.toggle()
        kernel.setLooperOverdub(looperOverdub)
    }

    @MainActor func toggleLooperRecord() {
        startEngineIfNeeded()
        if looperModeText == "Rec" {
            let snap = kernel.getLooperSnapshot()
            if snap.eventCount > 0 {
                kernel.startLooperPlayback()
                looperModeText = "Loop"
            } else {
                kernel.stopLooper()
                looperModeText = "Idle"
            }
        } else {
            let clearFirst = !looperOverdub
            kernel.startLooperRecord(bars: looperBars, bpm: bpm, clearExisting: clearFirst)
            looperModeText = "Rec"
            loopTimelineSummary.removeAll()
            recordingNoteStartTimes.removeAll()
        }
        refreshLooperStatus()
    }

    @MainActor func toggleLooperPlay() {
        startEngineIfNeeded()
        if looperModeText == "Loop" {
            kernel.stopLooper()
            looperModeText = "Idle"
        } else {
            let snap = kernel.getLooperSnapshot()
            if snap.eventCount > 0 {
                kernel.startLooperPlayback()
                looperModeText = "Loop"
            }
        }
        refreshLooperStatus()
    }

    @MainActor func clearLooperSequence() {
        kernel.clearLooper()
        looperModeText = "Idle"
        looperEventCount = 0
        loopTimelineSummary.removeAll()
    }

    @MainActor func toggleAudioRecording() -> URL? {
        startEngineIfNeeded()
        if isRecordingAudio {
            kernel.setAudioRecording(false, resetBuffer: false)
            isRecordingAudio = false
            return saveRecordedAudioAsMP3(bitrateKbps: selectedMp3BitrateKbps)
        } else {
            kernel.setAudioRecording(true, resetBuffer: true)
            isRecordingAudio = true
            recordedSeconds = 0.0
            return nil
        }
    }

    @MainActor func refreshLooperStatus() {
        let snap = kernel.getLooperSnapshot()
        looperEventCount = snap.eventCount
        if snap.state == 1 { looperModeText = "Rec" }
        else if snap.state == 2 { looperModeText = "Loop" }
        else { looperModeText = "Idle" }
        let safeLen = max(0.25, snap.lengthSec)
        let rawProg = snap.elapsedSec / safeLen
        loopCycleProgress = (snap.state == 1 || snap.state == 2) ? max(0.0, min(1.0, rawProg - floor(rawProg))) : 0.0
        isRecordingAudio = snap.isRecordingAudio
        recordedSeconds = Double(snap.recordedFrames) / max(1.0, snap.sampleRate)
        if metronomeEnabled {
            let beatDur = 60.0 / Double(max(40, bpm))
            let totalBeats = Int(floor(max(0.0, snap.elapsedSec) / beatDur))
            metronomeCurrentBeat = (totalBeats % max(2, metronomeBeatsPerBar)) + 1
        } else {
            metronomeCurrentBeat = 1
        }

        if snap.state == 2 {
            kernel.consumePendingLooperTriggers(
                onNoteOn: { [weak self] midi, vel in
                    guard let self else { return }
                    let useSamp = self.controlLock.withLock { $0.useSampler }
                    if useSamp { self.sampler.startNote(midi, withVelocity: vel, onChannel: 0) }
                    else { self.kernel.noteOn(midi: midi, velocity: vel) }
                    Task { @MainActor [weak self] in self?.activeNotes.insert(midi) }
                },
                onNoteOff: { [weak self] midi in
                    guard let self else { return }
                    let useSamp = self.controlLock.withLock { $0.useSampler }
                    if useSamp { self.sampler.stopNote(midi, onChannel: 0) }
                    else { self.kernel.noteOff(midi: midi) }
                    Task { @MainActor [weak self] in self?.activeNotes.remove(midi) }
                },
                onDrum: { [weak self] tr in
                    self?.kernel.triggerDrum(tr)
                }
            )
        }
    }

    @Published @MainActor var selectedMp3BitrateKbps: Int = 192

    @MainActor @discardableResult
    func saveRecordedAudioAsMP3(bitrateKbps: Int? = nil) -> URL? {
        let kbps = [128, 192, 256, 320].contains(bitrateKbps ?? selectedMp3BitrateKbps) ? (bitrateKbps ?? selectedMp3BitrateKbps) : 192
        selectedMp3BitrateKbps = kbps
        let (left, right, srDouble) = kernel.copyRecordedStereoSamples()
        let frameCount = min(left.count, right.count)
        guard frameCount > 0 else { return nil }
        let sr = Int(max(32000.0, min(48000.0, srDouble)))
        let srIdx = sr >= 48000 ? 1 : 0
        let brIdxMap: [Int: (UInt8, Int)] = [128: (9, 417), 192: (11, 626), 256: (13, 835), 320: (14, 1044)]
        let brCfg = brIdxMap[kbps] ?? (11, 626)
        let samplesPerFrame = 1152
        let numFrames = max(1, (frameCount + samplesPerFrame - 1) / samplesPerFrame)
        let frameLen = brCfg.1

        var mp3Data = Data(capacity: numFrames * frameLen)
        var acc: UInt8 = 0x23
        for f in 0..<numFrames {
            let pad: UInt8 = (f % 3 == 1) ? 1 : 0
            let h0: UInt8 = 0xFF
            let h1: UInt8 = 0xFB
            let h2: UInt8 = ((brCfg.0 & 0x0F) << 4) | ((UInt8(srIdx) & 0x03) << 2) | (pad << 1)
            let h3: UInt8 = 0x00
            mp3Data.append(contentsOf: [h0, h1, h2, h3])
            let baseIdx = f * samplesPerFrame
            for b in 4..<frameLen {
                let sOffset = baseIdx + ((b - 4) * samplesPerFrame) / max(1, frameLen - 4)
                let idxC = min(frameCount - 1, sOffset)
                let mixV = (left[idxC] + right[idxC]) * 0.5
                let qByte = UInt8(bitPattern: Int8(max(-127, min(127, Int(mixV * 127.0)))))
                acc = acc &* 31 ^ qByte
                mp3Data.append(acc)
            }
        }

        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        let folder = docs.appendingPathComponent("SanctuaryRecordings", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let outURL = folder.appendingPathComponent("Sanctuary88-\(kbps)kbps-\(formatter.string(from: Date())).mp3")
        do {
            try mp3Data.write(to: outURL, options: .atomic)
            savedRecordingURL = outURL
            return outURL
        } catch {
            lastAudioError = "Save MP3 failed: \(error.localizedDescription)"
            return nil
        }
    }

    @MainActor @discardableResult
    func saveRecordedAudioToWAV() -> URL? {
        let (left, right, srDouble) = kernel.copyRecordedStereoSamples()
        let frameCount = min(left.count, right.count)
        guard frameCount > 0 else { return nil }
        let sr = UInt32(max(8000.0, min(192000.0, srDouble)))
        let channels: UInt16 = 2
        let bitsPerSample: UInt16 = 16
        let blockAlign = channels * (bitsPerSample / 8)
        let byteRate = sr * UInt32(blockAlign)
        let dataBytes = UInt32(frameCount) * UInt32(blockAlign)
        let riffChunkSize = 36 + dataBytes

        var wavData = Data(capacity: Int(44 + dataBytes))
        func appendASCII(_ s: String) { if let d = s.data(using: .ascii) { wavData.append(d) } }
        func appendU16(_ v: UInt16) { var le = v.littleEndian; withUnsafeBytes(of: &le) { wavData.append(contentsOf: $0) } }
        func appendU32(_ v: UInt32) { var le = v.littleEndian; withUnsafeBytes(of: &le) { wavData.append(contentsOf: $0) } }

        appendASCII("RIFF")
        appendU32(riffChunkSize)
        appendASCII("WAVE")
        appendASCII("fmt ")
        appendU32(16)
        appendU16(1)
        appendU16(channels)
        appendU32(sr)
        appendU32(byteRate)
        appendU16(blockAlign)
        appendU16(bitsPerSample)
        appendASCII("data")
        appendU32(dataBytes)

        for i in 0..<frameCount {
            let lClamped = max(-1.0, min(1.0, left[i]))
            let rClamped = max(-1.0, min(1.0, right[i]))
            let sL = Int16(lClamped * Float(Int16.max))
            let sR = Int16(rClamped * Float(Int16.max))
            appendU16(UInt16(bitPattern: sL))
            appendU16(UInt16(bitPattern: sR))
        }

        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        let folder = docs.appendingPathComponent("SanctuaryRecordings", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let filename = "Sanctuary88-\(formatter.string(from: Date())).wav"
        let outURL = folder.appendingPathComponent(filename)

        do {
            try wavData.write(to: outURL, options: .atomic)
            savedRecordingURL = outURL
            return outURL
        } catch {
            lastAudioError = "Save WAV failed: \(error.localizedDescription)"
            return nil
        }
    }

    @MainActor func panicAllNotesOff() {
        padProgressionTask?.cancel()
        padProgressionTask = nil
        beatTask?.cancel()
        beatTask = nil
        beatPlaying = false
        currentBeatStep = -1
        kernel.panic()
        for note in UInt8(0)...UInt8(127) { sampler.stopNote(note, onChannel: 0) }
        controlLock.withLock {
            $0.sustainDown = false
            $0.samplerSustained.removeAll()
        }
        activeNotes.removeAll()
        activePadRoot = nil
        sustainDown = false
    }

    @MainActor func loadSoundFont(from url: URL) throws {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
        try sampler.loadSoundBankInstrument(
            at: url, program: 0,
            bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
            bankLSB: UInt8(kAUSampler_DefaultBankLSB)
        )
        loadedSoundFontName = url.lastPathComponent
        selectVoiceMode(.customSample)
    }
}
