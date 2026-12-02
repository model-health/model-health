import AVFoundation
import Foundation
import ModelHealthCapture
import UIKit

/// Glue between the SDK and the example UI: owns the `CaptureCamera` and mirrors its streams. All wording lives
/// here, as it would in a host app.
@MainActor
final class CaptureModel: ObservableObject {
    @Published private(set) var state: CaptureState = .idle
    @Published private(set) var uploads: [String: UploadProgress] = [:]
    @Published private(set) var pendingVideos: [PendingVideo] = []
    @Published private(set) var banner: String?
    @Published private(set) var isPrepared = false
    @Published var errorMessage: String?

    private(set) var camera: CaptureCamera?
    private var observers: [Task<Void, Never>] = []

    init() {
        do {
            // The default configuration accepts session links on modelhealth.io over https. To test against your own
            // backend, add its host to `allowedHosts`. Debug builds also accept a local http backend
            // (`allowsInsecureSessionLinks`); never ship that.
#if DEBUG
            camera = try CaptureCamera(configuration: CaptureConfiguration(allowsInsecureSessionLinks: true))
#else
            camera = try CaptureCamera(configuration: CaptureConfiguration())
#endif
        } catch {
            errorMessage = error.localizedDescription
        }
        observe()
        refreshPendingVideos()
    }

    var previewLayer: AVCaptureVideoPreviewLayer? {
        camera?.previewLayer
    }

    func prepare() async {
        guard let camera, !isPrepared else {
            return
        }
        do {
            try await camera.prepare()
            isPrepared = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func disconnect() {
        Task {
            await camera?.disconnect()
        }
    }

    func handleIncomingURL(_ url: URL) {
        camera?.handleIncomingURL(url)
    }

    func retry(_ video: PendingVideo) {
        perform { try await $0.retryUpload(video.id) }
    }

    func stop(_ video: PendingVideo) {
        perform { try await $0.stopUpload(video.id) }
    }

    func delete(_ video: PendingVideo) {
        perform { try await $0.deleteVideo(video.id) }
    }

    private func perform(_ action: @escaping (CaptureCamera) async throws -> Void) {
        guard let camera else {
            return
        }
        Task {
            do {
                try await action(camera)
            } catch {
                errorMessage = error.localizedDescription
            }
            refreshPendingVideos()
        }
    }

    private func refreshPendingVideos() {
        pendingVideos = camera?.pendingVideos ?? []
    }

    private func observe() {
        guard let camera else {
            return
        }

        observers = [
            Task { [weak self] in
                for await state in camera.states {
                    self?.apply(state)
                }
            },
            Task { [weak self] in
                for await event in camera.events {
                    self?.show(event)
                }
            },
            Task { [weak self] in
                for await progress in camera.uploadProgress {
                    self?.uploads[progress.videoID] = progress
                    self?.refreshPendingVideos()
                }
            },
            Task { [weak self] in
                for await code in camera.detectedQRCodes {
                    do {
                        try await camera.connect(qrCode: code)
                    } catch {
                        self?.errorMessage = error.localizedDescription
                    }
                }
            }
        ]
    }

    private func apply(_ state: CaptureState) {
        self.state = state
        // Host requirement: keep the screen awake while the phone is part of a session.
        switch state {
        case .connected, .recording:
            UIApplication.shared.isIdleTimerDisabled = true

        case .idle, .expired:
            UIApplication.shared.isIdleTimerDisabled = false

        @unknown default:
            break
        }
        refreshPendingVideos()
    }

    private func show(_ event: CaptureEvent) {
        if let message = Self.alertMessage(for: event) {
            errorMessage = message
        } else if case .networkConnected = event {
            banner = nil
        } else if let message = Self.bannerMessage(for: event) {
            banner = message
        }
    }

    private static func alertMessage(for event: CaptureEvent) -> String? {
        switch event {
        case .microphoneAccessDenied:
            "Microphone access is off. Turn it on in Settings for best-quality results."

        case .connectionFailed(let error), .recordingFailed(let error):
            error.localizedDescription

        case .sessionUnavailable(let error):
            "This session is not available: \(error.localizedDescription)"

        case .uploadFailed(_, let error):
            "Upload failed: \(error.localizedDescription)"

        default:
            nil
        }
    }

    private static func bannerMessage(for event: CaptureEvent) -> String? {
        switch event {
        case .networkDisconnected:
            "No network connection"

        case .sessionRedirected:
            "Session redirected successfully"

        case .sessionRedirectFailed:
            "Session redirection failed"

        case .uploadsDisabled:
            "Video uploads disabled"

        case .uploadsEnabled:
            "Video uploads enabled"

        case .uploadsFlushing:
            "Uploading stored videos"

        case .videoSavedWithoutUpload:
            "Video saved to device"

        default:
            nil
        }
    }
}
