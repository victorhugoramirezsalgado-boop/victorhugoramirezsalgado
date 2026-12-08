import AVFoundation
import Foundation

/// Procesador de voz en tiempo real basado en AVAudioEngine.
/// Soporta cambio inmediato entre presets y transición automática tras el primer instante.
final class VoiceDSPProcessor: ObservableObject {
    private let engine = AVAudioEngine()
    private let pitchUnit = AVAudioUnitTimePitch()
    private let eqUnit = AVAudioUnitEQ(numberOfBands: 2)
    private let reverbUnit = AVAudioUnitReverb()

    private var transitionWorkItem: DispatchWorkItem?

    @Published private(set) var isRunning = false
    @Published var activePreset: VoicePreset = .natural {
        didSet { applyPreset(activePreset) }
    }

    init() {
        configureNodes()
        applyPreset(.natural)
    }

    private func configureNodes() {
        // Banda 0: Graves (120 Hz)
        let bassBand = eqUnit.bands[0]
        bassBand.filterType = .lowShelf
        bassBand.frequency = 120
        bassBand.bypass = false

        // Banda 1: Presencia (2800 Hz)
        let presenceBand = eqUnit.bands[1]
        presenceBand.filterType = .parametric
        presenceBand.frequency = 2800
        presenceBand.bandwidth = 1.0
        presenceBand.bypass = false

        reverbUnit.loadFactoryPreset(.mediumRoom)

        engine.attach(pitchUnit)
        engine.attach(eqUnit)
        engine.attach(reverbUnit)
    }

    func applyPreset(_ preset: VoicePreset) {
        pitchUnit.pitch = preset.pitchCents
        eqUnit.bands[0].gain = preset.bassGainDB
        eqUnit.bands[1].gain = preset.presenceGainDB
        reverbUnit.wetDryMix = preset.reverbMix
    }

    /// Inicia con voz natural durante `delaySeconds` y luego activa automáticamente `targetPreset`.
    func startWithAutoTransition(to targetPreset: VoicePreset, delaySeconds: TimeInterval = 0.8) throws {
        transitionWorkItem?.cancel()
        activePreset = .natural
        try startLocalMonitor()

        guard targetPreset != .natural else { return }

        let workItem = DispatchWorkItem { [weak self] in
            self?.activePreset = targetPreset
        }
        transitionWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delaySeconds, execute: workItem)
    }

    func startLocalMonitor() throws {
        guard !isRunning else { return }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)

        engine.connect(input, to: pitchUnit, format: format)
        engine.connect(pitchUnit, to: eqUnit, format: format)
        engine.connect(eqUnit, to: reverbUnit, format: format)
        engine.connect(reverbUnit, to: engine.mainMixerNode, format: format)

        try engine.start()
        isRunning = true
    }

    func stop() {
        transitionWorkItem?.cancel()
        transitionWorkItem = nil
        guard isRunning else { return }
        engine.stop()
        engine.disconnectNodeInput(pitchUnit)
        isRunning = false
    }
}
