import SwiftUI

struct DialerView: View {
    @EnvironmentObject private var callManager: CallManager

    private let keypadRows = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["+", "0", "⌫"]
    ]

    // Las 3 voces solicitadas + Natural para desactivar el filtro
    private let voiceButtons: [VoicePreset] = [.mujer, .hombreRanchero, .privacidadSutil, .natural]

    var body: some View {
        VStack(spacing: 14) {
            Text("Marcador VoIP")
                .font(.headline)
                .foregroundStyle(.secondary)

            // Número marcado
            TextField("+52 646 000 0000", text: $callManager.phoneNumber)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .multilineTextAlignment(.center)
                .keyboardType(.phonePad)
                .padding(.vertical, 6)

            Text(callManager.callStatusText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // Selector de 3 voces en vivo + Natural
            VStack(alignment: .leading, spacing: 8) {
                Text("Elige tu voz en vivo")
                    .font(.subheadline.weight(.semibold))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(voiceButtons) { preset in
                        Button {
                            callManager.selectVoice(preset)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: preset.systemIcon)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.rawValue)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(1)
                                    Text(preset.subtitle)
                                        .font(.caption2)
                                        .opacity(0.8)
                                }
                                Spacer()
                            }
                            .padding(10)
                            .background(
                                callManager.selectedVoice == preset
                                ? Color.accentColor
                                : Color(.secondarySystemBackground)
                            )
                            .foregroundStyle(
                                callManager.selectedVoice == preset
                                ? Color.white
                                : Color.primary
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                Toggle("Inicio normal y cambio automático (0.8s)", isOn: $callManager.autoTransitionEnabled)
                    .font(.caption)
                    .padding(.top, 4)
            }
            .padding(.horizontal)

            // Teclado numérico
            VStack(spacing: 10) {
                ForEach(keypadRows, id: \.self) { row in
                    HStack(spacing: 20) {
                        ForEach(row, id: \.self) { key in
                            Button {
                                handleKey(key)
                            } label: {
                                Text(key)
                                    .font(.title2.weight(.medium))
                                    .frame(width: 70, height: 52)
                                    .background(Color(.tertiarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Botones de acción: Probar voz y Llamar/Colgar
            HStack(spacing: 16) {
                Button {
                    callManager.toggleVoiceTest()
                } label: {
                    Label(callManager.dsp.isRunning ? "Detener prueba" : "Probar voz", systemImage: "mic.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    if callManager.isCalling {
                        callManager.endCall()
                    } else {
                        callManager.startCall()
                    }
                } label: {
                    Label(
                        callManager.isCalling ? "Colgar" : "Llamar",
                        systemImage: callManager.isCalling ? "phone.down.fill" : "phone.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(callManager.isCalling ? Color.red : Color.green)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
    }

    private func handleKey(_ key: String) {
        if key == "⌫" {
            if !callManager.phoneNumber.isEmpty {
                callManager.phoneNumber.removeLast()
            }
        } else {
            callManager.phoneNumber.append(key)
        }
    }
}
