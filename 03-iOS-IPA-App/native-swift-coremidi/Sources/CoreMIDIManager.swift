import Foundation
import Combine
import CoreMIDI
import os

final class CoreMIDIManager: ObservableObject, @unchecked Sendable {
    @Published @MainActor var connectedDeviceName: String = "Plug USB-C / BLE MIDI"
    @Published @MainActor var connectedCount: Int = 0
    @Published @MainActor var midiActivity: Bool = false
    @Published @MainActor var selectedChannel: Int = -1 // -1 = Omni (All 1-16), 0..15 = Ch 1..16
    @Published @MainActor var lastEventText: String = "Waiting for MIDI input..."

    private var midiClient = MIDIClientRef()
    private var inputPort = MIDIPortRef()

    private struct Callbacks: Sendable {
        var onNoteOn: (@Sendable (UInt8, UInt8) -> Void)?
        var onNoteOff: (@Sendable (UInt8) -> Void)?
        var onControlChange: (@Sendable (UInt8, UInt8) -> Void)?
        var selectedChannel: Int = -1
    }
    private let callbacksLock = OSAllocatedUnfairLock(initialState: Callbacks())

    var onNoteOn: (@Sendable (UInt8, UInt8) -> Void)? {
        get { callbacksLock.withLock { $0.onNoteOn } }
        set { callbacksLock.withLock { $0.onNoteOn = newValue } }
    }

    var onNoteOff: (@Sendable (UInt8) -> Void)? {
        get { callbacksLock.withLock { $0.onNoteOff } }
        set { callbacksLock.withLock { $0.onNoteOff = newValue } }
    }

    var onControlChange: (@Sendable (UInt8, UInt8) -> Void)? {
        get { callbacksLock.withLock { $0.onControlChange } }
        set { callbacksLock.withLock { $0.onControlChange = newValue } }
    }

    @MainActor
    func setChannelFilter(_ channel: Int) {
        let clamped = max(-1, min(15, channel))
        selectedChannel = clamped
        callbacksLock.withLock { $0.selectedChannel = clamped }
    }

    init() {
        enableNetworkMIDI()
        setupCoreMIDI()
    }

    deinit {
        if inputPort != 0 {
            MIDIPortDispose(inputPort)
        }
        if midiClient != 0 {
            MIDIClientDispose(midiClient)
        }
    }

    private func enableNetworkMIDI() {
        #if os(iOS)
        let rtp = MIDINetworkSession.default()
        rtp.isEnabled = true
        rtp.connectionPolicy = .anyone
        #endif
    }

    private func setupCoreMIDI() {
        let clientStatus = MIDIClientCreateWithBlock("SanctuaryKeys88Client" as CFString, &midiClient) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.connectAllSources()
            }
        }
        guard clientStatus == noErr else { return }

        let portStatus = MIDIInputPortCreateWithProtocol(
            midiClient,
            "SanctuaryInput" as CFString,
            ._1_0,
            &inputPort
        ) { [weak self] eventList, _ in
            self?.handleEventList(eventList)
        }
        guard portStatus == noErr else { return }

        Task { @MainActor [weak self] in
            self?.connectAllSources()
        }
    }

    @MainActor
    func rescanSources() {
        enableNetworkMIDI()
        if midiClient == 0 || inputPort == 0 {
            setupCoreMIDI()
        }
        connectAllSources()
    }

    @MainActor
    func connectAllSources() {
        guard inputPort != 0 else { return }

        var uniqueSources: [MIDIEndpointRef] = []
        var seenRefs = Set<UInt32>()

        let srcCount = MIDIGetNumberOfSources()
        if srcCount > 0 {
            for i in 0..<srcCount {
                let src = MIDIGetSource(i)
                if src != 0 && !seenRefs.contains(src) {
                    seenRefs.insert(src)
                    uniqueSources.append(src)
                }
            }
        }

        let devCount = MIDIGetNumberOfDevices()
        if devCount > 0 {
            for d in 0..<devCount {
                let dev = MIDIGetDevice(d)
                guard dev != 0 else { continue }
                let entCount = MIDIDeviceGetNumberOfEntities(dev)
                for e in 0..<entCount {
                    let ent = MIDIDeviceGetEntity(dev, e)
                    guard ent != 0 else { continue }
                    let sCount = MIDIEntityGetNumberOfSources(ent)
                    for s in 0..<sCount {
                        let src = MIDIEntityGetSource(ent, s)
                        if src != 0 && !seenRefs.contains(src) {
                            seenRefs.insert(src)
                            uniqueSources.append(src)
                        }
                    }
                }
            }
        }

        connectedCount = uniqueSources.count
        guard !uniqueSources.isEmpty else {
            connectedDeviceName = "Plug USB-C / BLE MIDI"
            return
        }

        var names: [String] = []
        for src in uniqueSources {
            MIDIPortConnectSource(inputPort, src, nil)
            var name: Unmanaged<CFString>?
            if MIDIObjectGetStringProperty(src, kMIDIPropertyDisplayName, &name) == noErr,
               let cfStr = name?.takeRetainedValue() {
                let displayName = cfStr as String
                if !displayName.isEmpty {
                    names.append(displayName)
                }
            } else {
                var entity: MIDIEntityRef = 0
                if MIDIEndpointGetEntity(src, &entity) == noErr, entity != 0 {
                    var dev: MIDIDeviceRef = 0
                    if MIDIEntityGetDevice(entity, &dev) == noErr, dev != 0,
                       MIDIObjectGetStringProperty(dev, kMIDIPropertyName, &name) == noErr,
                       let dStr = name?.takeRetainedValue() {
                        let devName = dStr as String
                        if !devName.isEmpty {
                            names.append(devName)
                        }
                    }
                }
            }
        }
        connectedDeviceName = names.first ?? "MIDI Controller (\(uniqueSources.count))"
    }

    private static let noteLabels = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    private func handleEventList(_ eventList: UnsafePointer<MIDIEventList>) {
        let chFilter = callbacksLock.withLock { $0.selectedChannel }
        var triggered = false
        var lastSummary: String? = nil

        for packetPtr in eventList.unsafeSequence() {
            let packet = packetPtr.pointee
            guard packet.wordCount >= 1 else { continue }
            let word = packet.words.0
            let messageType = UInt8((word >> 28) & 0x0F)

            if messageType == 0x2 {
                let status = UInt8((word >> 16) & 0xFF)
                let channel = Int(status & 0x0F)
                if chFilter >= 0 && chFilter != channel { continue }

                let data1 = UInt8((word >> 8) & 0x7F)
                let data2 = UInt8(word & 0x7F)
                let cmd = status & 0xF0

                if cmd == 0x90 && data2 > 0 {
                    onNoteOn?(data1, data2)
                    let name = Self.noteLabels[Int(data1) % 12]
                    let oct = (Int(data1) / 12) - 1
                    lastSummary = "Note On \(name)\(oct) · vel \(data2) · Ch \(channel + 1)"
                    triggered = true
                } else if cmd == 0x80 || (cmd == 0x90 && data2 == 0) {
                    onNoteOff?(data1)
                    triggered = true
                } else if cmd == 0xB0 {
                    onControlChange?(data1, data2)
                    lastSummary = "CC\(data1) = \(data2) · Ch \(channel + 1)"
                    triggered = true
                }
            }
        }

        if triggered {
            let summary = lastSummary
            Task { @MainActor [weak self] in
                guard let self else { return }
                if let s = summary { self.lastEventText = s }
                self.midiActivity = true
                try? await Task.sleep(nanoseconds: 110_000_000)
                self.midiActivity = false
            }
        }
    }
}
