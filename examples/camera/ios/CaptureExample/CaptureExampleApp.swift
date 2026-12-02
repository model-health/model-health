import ModelHealthCapture
import SwiftUI

@main
struct CaptureExampleApp: App {
    @StateObject private var model: CaptureModel

    init() {
        // Host requirement: clean up once at launch, before the camera is created.
        CaptureCamera.cleanUpOnLaunch()
        _model = StateObject(wrappedValue: CaptureModel())
    }

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                // Host requirement: forward universal links that carry a session status URL.
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    if let url = activity.webpageURL {
                        model.handleIncomingURL(url)
                    }
                }
        }
    }
}
