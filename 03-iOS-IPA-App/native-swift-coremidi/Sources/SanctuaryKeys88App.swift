import SwiftUI

@main
struct SanctuaryKeys88App: App {
    @StateObject private var audioEngine = WorshipAudioEngine()
    @StateObject private var midiManager = CoreMIDIManager()
    @Environment(\.scenePhase) private var scenePhase

    private let appBg = Color(red: 0.028, green: 0.032, blue: 0.048)

    var body: some Scene {
        WindowGroup {
            ContentView(audioEngine: audioEngine, midiManager: midiManager)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(appBg.ignoresSafeArea())
                .preferredColorScheme(.dark)
                .onAppear {
                    audioEngine.activateAndEnsureRunning()
                    wireHardwareMIDI()
                }
                .onChange(of: scenePhase) { phase in
                    if phase == .active {
                        audioEngine.activateAndEnsureRunning()
                        midiManager.rescanSources()
                    }
                }
        }
    }

    private func wireHardwareMIDI() {
        let engine = audioEngine
        midiManager.onNoteOn = { note, vel in
            engine.noteOn(midiNote: note, velocity: vel)
        }
        midiManager.onNoteOff = { note in
            engine.noteOff(midiNote: note)
        }
        midiManager.onControlChange = { cc, val in
            if cc == 64 {
                engine.setSustain(val >= 64)
            } else if cc == 1 || cc == 11 {
                engine.setSwell(Float(val) / 127.0)
            }
        }
    }
}
