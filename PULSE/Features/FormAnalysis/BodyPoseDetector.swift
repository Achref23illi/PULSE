//
//  BodyPoseDetector.swift
//  PULSE
//
//  Vision body-pose detection. Wraps VNDetectHumanBodyPoseRequest, normalises
//  observed joint locations to 0…1 frame coordinates, and emits a `Skeleton`
//  for the overlay to render.
//

import Vision
import CoreVideo
import CoreGraphics

struct BodySkeleton: Equatable {
    /// Joint name → (point in 0…1, confidence 0…1).
    var joints: [VNHumanBodyPoseObservation.JointName: CGPoint]

    static let empty = BodySkeleton(joints: [:])
}

/// Common skeleton edges. Each tuple is (from, to).
let skeletonEdges: [(VNHumanBodyPoseObservation.JointName, VNHumanBodyPoseObservation.JointName)] = [
    (.nose, .neck),
    (.neck, .leftShoulder), (.neck, .rightShoulder),
    (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
    (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
    (.neck, .root),
    (.root, .leftHip), (.root, .rightHip),
    (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
    (.rightHip, .rightKnee), (.rightKnee, .rightAnkle),
]

@MainActor
final class BodyPoseDetector {

    private let request = VNDetectHumanBodyPoseRequest()
    private let queue = DispatchQueue(label: "pulse.pose.queue", qos: .userInitiated)

    /// Process a sample buffer asynchronously, returning the latest skeleton
    /// (or `.empty` if no body detected).
    func detect(in sampleBuffer: CMSampleBuffer) async -> BodySkeleton {
        await withCheckedContinuation { cont in
            queue.async {
                guard let pixel = CMSampleBufferGetImageBuffer(sampleBuffer) else {
                    cont.resume(returning: .empty); return
                }
                let handler = VNImageRequestHandler(cvPixelBuffer: pixel, orientation: .leftMirrored, options: [:])
                do {
                    try handler.perform([self.request])
                    if let obs = self.request.results?.first as? VNHumanBodyPoseObservation {
                        let recognized = (try? obs.recognizedPoints(.all)) ?? [:]
                        var joints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
                        for (name, point) in recognized where point.confidence > 0.3 {
                            // Vision uses bottom-left origin; flip Y for SwiftUI top-left.
                            joints[name] = CGPoint(x: point.location.x, y: 1 - point.location.y)
                        }
                        cont.resume(returning: BodySkeleton(joints: joints))
                    } else {
                        cont.resume(returning: .empty)
                    }
                } catch {
                    cont.resume(returning: .empty)
                }
            }
        }
    }
}
