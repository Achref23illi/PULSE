//
//  CameraSession.swift
//  PULSE
//
//  AVFoundation camera session that publishes the latest CMSampleBuffer for
//  Vision processing and renders a SwiftUI-friendly preview via UIView wrap.
//

import AVFoundation
import SwiftUI

@Observable
@MainActor
final class CameraSession: NSObject {

    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "pulse.camera.queue", qos: .userInitiated)
    private var output = AVCaptureVideoDataOutput()

    var onFrame: ((CMSampleBuffer) -> Void)?
    var isRunning: Bool = false
    var authorizationStatus: AVAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    }

    /// Requests camera permission, configures the session for the front
    /// (selfie) camera, and starts streaming. Throws on missing permission
    /// or device.
    func start() async throws {
        if authorizationStatus == .notDetermined {
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            authorizationStatus = granted ? .authorized : .denied
        }
        guard authorizationStatus == .authorized else {
            throw NSError(domain: "Camera", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Camera permission denied"])
        }

        try await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            await self.configure()
        }.value

        session.startRunning()
        isRunning = true
    }

    func stop() {
        session.stopRunning()
        isRunning = false
    }

    private func configure() async {
        await MainActor.run { session.beginConfiguration() }

        defer {
            Task { @MainActor in session.commitConfiguration() }
        }

        await MainActor.run {
            session.sessionPreset = .high

            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
                  let input = try? AVCaptureDeviceInput(device: camera),
                  session.canAddInput(input) else { return }
            session.addInput(input)

            output.setSampleBufferDelegate(self, queue: queue)
            output.alwaysDiscardsLateVideoFrames = true
            output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            if session.canAddOutput(output) {
                session.addOutput(output)
            }
            if let conn = output.connection(with: .video) {
                conn.videoOrientation = .portrait
                conn.isVideoMirrored = true
            }
        }
    }
}

extension CameraSession: @preconcurrency AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        Task { @MainActor in
            self.onFrame?(sampleBuffer)
        }
    }
}

// MARK: - SwiftUI bridge

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let v = PreviewView()
        v.previewLayer.session = session
        v.previewLayer.videoGravity = .resizeAspectFill
        return v
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}
