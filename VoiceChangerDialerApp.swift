import SwiftUI

@main
struct VoiceChangerDialerApp: App {
    @StateObject private var callManager = CallManager()

    var body: some Scene {
        WindowGroup {
            DialerView()
                .environmentObject(callManager)
        }
    }
}
