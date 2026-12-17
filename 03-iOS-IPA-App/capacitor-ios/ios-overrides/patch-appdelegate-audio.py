#!/usr/bin/env python3
"""Patches Capacitor's generated ios/App/App/AppDelegate.swift to force AVAudioSession .playback
so Web Audio plays through the iPhone built-in speaker even in Silent Mode."""
import os, sys

path = "ios/App/App/AppDelegate.swift"
if not os.path.exists(path):
    print(f"[WARN] {path} not found; skipping AVAudioSession patch.")
    sys.exit(0)

text = open(path, "r", encoding="utf-8").read()
if "SanctuaryConfigureAudioSession" in text:
    print("[OK] AppDelegate.swift already patched for .playback audio session.")
    sys.exit(0)

if "import AVFoundation" not in text:
    text = "import AVFoundation\n" + text

helper = """
    private func SanctuaryConfigureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        } catch {
            try? session.setCategory(.playback, mode: .default, options: [])
        }
        try? session.setActive(true)
    }
"""

# Inject call in application(_:didFinishLaunchingWithOptions:)
target_launch = "return true"
if "didFinishLaunchingWithOptions" in text and target_launch in text:
    idx_fn = text.find("didFinishLaunchingWithOptions")
    idx_ret = text.find(target_launch, idx_fn)
    if idx_ret != -1:
        text = text[:idx_ret] + "SanctuaryConfigureAudioSession()\n        " + text[idx_ret:]

# Inject call in applicationDidBecomeActive(_:)
if "func applicationDidBecomeActive" in text:
    idx_act = text.find("func applicationDidBecomeActive")
    idx_brace = text.find("{", idx_act)
    if idx_brace != -1:
        text = text[:idx_brace + 1] + "\n        SanctuaryConfigureAudioSession()" + text[idx_brace + 1:]

# Append helper method before final closing brace of class AppDelegate
last_brace = text.rfind("}")
if last_brace != -1:
    text = text[:last_brace] + helper + "}\n"

open(path, "w", encoding="utf-8").write(text)
print("[OK] Patched AppDelegate.swift with AVAudioSession .playback (speaker + Silent Mode fix).")
