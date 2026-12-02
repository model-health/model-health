import ModelHealthCapture
import SwiftUI

struct ContentView: View {
    @ObservedObject var model: CaptureModel

    var body: some View {
        ZStack(alignment: .bottom) {
            preview
                .ignoresSafeArea()

            VStack(spacing: 8) {
                if let banner = model.banner {
                    Text(banner)
                        .font(.footnote)
                        .padding(8)
                        .background(.thinMaterial, in: Capsule())
                }
                statusPanel
            }
            .padding()
        }
        .task {
            await model.prepare()
        }
        .alert(
            "Model Health",
            isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            ),
            actions: { Button("OK", role: .cancel) {} },
            message: { Text(model.errorMessage ?? "") }
        )
    }

    @ViewBuilder
    private var preview: some View {
        if model.isPrepared, let layer = model.previewLayer {
            CameraPreviewView(previewLayer: layer)
        } else {
            Color.black
        }
    }

    private var statusPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(describe(model.state))
                .font(.headline)

            if !model.pendingVideos.isEmpty {
                Text("Videos on this phone")
                    .font(.subheadline)
                ForEach(model.pendingVideos) { video in
                    row(for: video)
                }
            }

            switch model.state {
            case .connected, .recording:
                Button("Disconnect") {
                    model.disconnect()
                }
                .buttonStyle(.bordered)

            default:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func row(for video: PendingVideo) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("\(video.trialName ?? "trial") · \(video.frameRate) fps · \(describe(video.uploadPhase))")
                    .font(.caption)
                Spacer()
                Menu("Actions") {
                    Button("Retry upload") { model.retry(video) }
                    Button("Stop upload") { model.stop(video) }
                    Button("Delete", role: .destructive) { model.delete(video) }
                }
                .font(.caption)
            }
            if let progress = model.uploads[video.id], progress.phase == .uploading {
                ProgressView(value: progress.fractionCompleted)
            }
        }
    }

    private func describe(_ state: CaptureState) -> String {
        switch state {
        case .idle:
            model.isPrepared ? "Scan the QR code shown in the web app" : "Starting camera…"

        case .connected:
            "Mount the phone on a tripod and return to the web app"

        case .recording(let recording):
            "Recording \(recording.trialName ?? "trial") at \(recording.frameRate) fps"

        case .expired:
            "Session expired. Scan another QR code"

        @unknown default:
            ""
        }
    }

    private func describe(_ phase: UploadProgress.Phase?) -> String {
        switch phase {
        case nil:
            "not uploaded"

        case .queued:
            "queued"

        case .uploading:
            "uploading"

        case .paused:
            "paused by session"

        case .waitingForNetwork:
            "waiting for network"

        case .stopped:
            "stopped"

        case .completed:
            "uploaded"

        case .failed(let error):
            "failed: \(error.localizedDescription)"

        @unknown default:
            ""
        }
    }
}
