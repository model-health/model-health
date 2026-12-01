import ModelHealthCapture
import SwiftUI

@main
struct ModelHealthCameraExampleApp: App {
    @StateObject private var model: CaptureModel

    init() {
        // Host requirement: clean up once at launch, before the camera is created.
        CaptureCamera.cleanUpOnLaunch()
        _model = StateObject(wrappedValue: CaptureModel())
    }

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                // Host requirement: forward universal links that carry a session status URL. Links only reach the
                // app if it is configured for them (Associated Domains); otherwise scanning the QR code in-app is
                // the way to join a session.
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    if let url = activity.webpageURL {
                        model.handleIncomingURL(url)
                    }
                }
        }
    }
}
