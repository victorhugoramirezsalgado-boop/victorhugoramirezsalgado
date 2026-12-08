import Foundation

enum VoicePreset: String, CaseIterable, Identifiable {
    case natural = "Natural"
    case mujer = "Mujer"
    case hombreRanchero = "Hombre Ranchero"
    case privacidadSutil = "Privacidad Sutil"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .natural: return "Sin filtro"
        case .mujer: return "Aguda y clara"
        case .hombreRanchero: return "Grave norteño"
        case .privacidadSutil: return "Discreta y natural"
        }
    }

    var systemIcon: String {
        switch self {
        case .natural: return "waveform"
        case .mujer: return "person.wave.2.fill"
        case .hombreRanchero: return "music.mic"
        case .privacidadSutil: return "shield.lefthalf.filled"
        }
    }

    /// Cambio de tono en cents (100 cents = 1 semitono)
    var pitchCents: Float {
        switch self {
        case .natural: return 0
        case .mujer: return 520            // +5.2 semitonos
        case .hombreRanchero: return -380   // -3.8 semitonos (voz grave y robusta)
        case .privacidadSutil: return -160  // -1.6 semitonos (cambio natural difícil de reconocer)
        }
    }

    /// Ganancia de graves (120 Hz) en dB
    var bassGainDB: Float {
        switch self {
        case .natural: return 0
        case .mujer: return -6
        case .hombreRanchero: return 8
        case .privacidadSutil: return -2
        }
    }

    /// Ganancia de presencia/brillo (2800 Hz) en dB
    var presenceGainDB: Float {
        switch self {
        case .natural: return 0
        case .mujer: return 6
        case .hombreRanchero: return 3
        case .privacidadSutil: return 2.5
        }
    }

    /// Mezcla de reverberación (0 - 100)
    var reverbMix: Float {
        switch self {
        case .natural: return 0
        case .mujer: return 8
        case .hombreRanchero: return 22  // Eco cálido estilo escenario/cantina
        case .privacidadSutil: return 5
        }
    }
}
