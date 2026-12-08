import CallKit
import Foundation
import AVFoundation

/// Administra el estado de la llamada VoIP y la integración con CallKit / Twilio.
@MainActor
final class CallManager: NSObject, ObservableObject {
    @Published var phoneNumber: String = ""
    @Published var isCalling: Bool = false
    @Published var callStatusText: String = "Listo para llamar"
    @Published var selectedVoice: VoicePreset = .privacidadSutil
    @Published var autoTransitionEnabled: Bool = true

    let dsp = VoiceDSPProcessor()

    // Reemplaza con tu URL pública de ngrok o servidor en producción
    private let backendBaseURL = "https://TU-SERVIDOR-NGROK.ngrok-free.app"

    private let callController = CXCallController()
    private var activeCallUUID: UUID?

    func selectVoice(_ preset: VoicePreset) {
        selectedVoice = preset
        dsp.activePreset = preset
        if isCalling {
            callStatusText = "En llamada • Voz: \(preset.rawValue)"
        }
    }

    func toggleVoiceTest() {
        if dsp.isRunning {
            dsp.stop()
            callStatusText = "Prueba detenida"
        } else {
            do {
                if autoTransitionEnabled && selectedVoice != .natural {
                    try dsp.startWithAutoTransition(to: selectedVoice, delaySeconds: 0.8)
                    callStatusText = "Probando transición automática a: \(selectedVoice.rawValue)"
                } else {
                    dsp.activePreset = selectedVoice
                    try dsp.startLocalMonitor()
                    callStatusText = "Probando voz: \(selectedVoice.rawValue)"
                }
            } catch {
                callStatusText = "Error de micrófono: \(error.localizedDescription)"
            }
        }
    }

    func startCall() {
        let cleanNumber = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanNumber.isEmpty else {
            callStatusText = "Ingresa un número válido"
            return
        }

        let uuid = UUID()
        activeCallUUID = uuid
        isCalling = true
        callStatusText = "Conectando llamada con voz: \(selectedVoice.rawValue)..."

        let handle = CXHandle(type: .phoneNumber, value: cleanNumber)
        let startAction = CXStartCallAction(call: uuid, handle: handle)
        let transaction = CXTransaction(action: startAction)

        callController.request(transaction) { [weak self] error in
            Task { @MainActor in
                if let error = error {
                    self?.callStatusText = "Error CallKit: \(error.localizedDescription)"
                    self?.isCalling = false
                    return
                }
                await self?.connectTwilioCall(to: cleanNumber)
            }
        }
    }

    func endCall() {
        if let uuid = activeCallUUID {
            let endAction = CXEndCallAction(call: uuid)
            callController.request(CXTransaction(action: endAction)) { _ in }
        }
        dsp.stop()
        activeCallUUID = nil
        isCalling = false
        callStatusText = "Llamada finalizada"
    }

    private func connectTwilioCall(to destination: String) async {
        guard let url = URL(string: "\(backendBaseURL)/token?identity=ios_user") else {
            callStatusText = "URL de backend inválida"
            isCalling = false
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let _ = json["token"] as? String {
                // Aquí se invoca TwilioVoiceSDK.connect(options:delegate:) pasando `To: destination`
                // y el AudioDevice personalizado conectado a `dsp` (VoiceDSPProcessor).
                if autoTransitionEnabled && selectedVoice != .natural {
                    try? dsp.startWithAutoTransition(to: selectedVoice, delaySeconds: 0.8)
                    callStatusText = "En llamada (\(destination)) • Inicio normal → \(selectedVoice.rawValue)"
                } else {
                    dsp.activePreset = selectedVoice
                    try? dsp.startLocalMonitor()
                    callStatusText = "En llamada (\(destination)) • Voz: \(selectedVoice.rawValue)"
                }
            } else {
                callStatusText = "Token inválido del servidor"
                isCalling = false
            }
        } catch {
            callStatusText = "Sin conexión al backend: \(error.localizedDescription)"
            isCalling = false
        }
    }
}
