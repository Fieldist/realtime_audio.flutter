import AVFoundation

#if os(iOS)
private extension AVAudioSession {
    func isCarContext() -> Bool {
        let outputs = Set(currentRoute.outputs.map(\.portType))

       return outputs.contains(.carAudio)
            || (outputs.contains(.carAudio) && outputs.contains(.bluetoothHFP))
    }
}
#endif

class RealtimeAudioSession {
  #if os(iOS)
    let instance = AVAudioSession.sharedInstance()
  #endif

  var sampleRate: Double? {
    #if os(iOS)
      return instance.sampleRate
    #else
      return nil
    #endif
  }

  func configure(recorderEnabled: Bool) throws {
    #if os(iOS)
      if !recorderEnabled {
        try instance.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try instance.setPreferredInputOrientation(.portrait)
      } else {
        var options: AVAudioSession.CategoryOptions = [.duckOthers, .defaultToSpeaker]

        if !instance.isCarContext() {
            options.insert(.allowBluetooth)
        }

        try instance.setCategory(.playAndRecord, mode: .voiceChat, options: options)
        try instance.setPreferredInputOrientation(.portrait)
        try instance.setAllowHapticsAndSystemSoundsDuringRecording(false)

        // iOS 26 expanded mic modes to third-party apps. The default is Standard,
        // which applies less noise suppression than the voice processing pipeline
        // previously did automatically. Explicitly request Voice Isolation.
        if #available(iOS 15.0, *) {
            AVCaptureDevice.preferredMicrophoneMode = .voiceIsolation
        }
    }
    #endif
  }

  func activate() throws {
    #if os(iOS)
      try instance.setActive(true, options: [.notifyOthersOnDeactivation])
    #endif
  }

  func deactivate() throws {
    #if os(iOS)
      try instance.setActive(false)
    #endif
  }
}
