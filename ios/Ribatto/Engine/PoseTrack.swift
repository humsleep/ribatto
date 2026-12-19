import AVFoundation
import CoreGraphics
import Vision

/// The body lines of the player nearest the camera, frame by frame, for the
/// clip player's "Pose" overlay (Pro, in-app only — nothing is burned in).
///
/// Only the near player: on the test match (IMG_0939, 4K, camera behind the
/// baseline) Apple's body-pose request found the near player in 36 of 42
/// frames and the far player in none, even on a 2× crop. Drawing a skeleton
/// for someone it can't see would be worse than drawing nothing.
enum PoseTrack {
    /// One sampled frame: line segments in the picture's own unit square,
    /// origin top-left (as SwiftUI draws).
    struct Frame {
        let time: Double
        let bones: [(CGPoint, CGPoint)]
    }

    private static let bones: [(VNHumanBodyPoseObservation.JointName, VNHumanBodyPoseObservation.JointName)] = [
        (.neck, .nose),
        (.leftShoulder, .rightShoulder), (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip), (.rightShoulder, .rightHip), (.leftHip, .rightHip),
        (.leftHip, .leftKnee), (.leftKnee, .leftAnkle), (.rightHip, .rightKnee), (.rightKnee, .rightAnkle),
    ]

    /// Samples the file at `fps` and returns a frame for every sample where a
    /// near player was found. `progress` gets 0…1 on the caller's actor.
    static func track(url: URL, fps: Double = 15,
                      progress: @escaping @MainActor (Double) -> Void = { _ in }) async -> [Frame] {
        let asset = AVURLAsset(url: url)
        guard let duration = try? await asset.load(.duration).seconds,
              duration.isFinite, duration > 0 else { return [] }
        let gen = AVAssetImageGenerator(asset: asset)
        gen.appliesPreferredTrackTransform = true
        // Vision scales down anyway; a smaller decode is most of the speed.
        gen.maximumSize = CGSize(width: 1280, height: 1280)
        let tolerance = CMTime(seconds: 0.5 / fps, preferredTimescale: 600)
        gen.requestedTimeToleranceBefore = tolerance
        gen.requestedTimeToleranceAfter = tolerance
        let count = max(1, Int(duration * fps))
        var frames: [Frame] = []
        // One frame at a time, not `images(for:)`: that one can decode ahead
        // of Vision (no documented backpressure) and does not promise order,
        // which `frame(at:)`'s binary search relies on.
        for i in 0..<count {
            if Task.isCancelled { break }
            let requested = CMTime(seconds: Double(i) / fps, preferredTimescale: 600)
            guard let (image, actual) = try? await gen.image(at: requested) else { continue }
            // Decoded frames and Vision buffers pile up without a pool: fine
            // on a Mac, fatal on a phone for a long rally (CLAUDE.md).
            let bones = autoreleasepool { near(in: image) }
            if let bones { frames.append(Frame(time: actual.seconds, bones: bones)) }
            if i % 10 == 9 { await progress(Double(i + 1) / Double(count)) }
        }
        return frames
    }

    /// The tallest confidently seen body, if it is big enough to be the near
    /// player (more than an eighth of the picture's height).
    static func near(in image: CGImage) -> [(CGPoint, CGPoint)]? {
        let request = VNDetectHumanBodyPoseRequest()
        try? VNImageRequestHandler(cgImage: image).perform([request])
        var best: (height: CGFloat, points: [VNHumanBodyPoseObservation.JointName: VNRecognizedPoint])?
        for body in request.results ?? [] {
            let points = ((try? body.recognizedPoints(.all)) ?? [:]).filter { $0.value.confidence > 0.3 }
            guard points.count >= 6 else { continue }
            let ys = points.values.map(\.location.y)
            let height = (ys.max() ?? 0) - (ys.min() ?? 0)
            if height > (best?.height ?? 0) { best = (height, points) }
        }
        guard let best, best.height > 0.12 else { return nil }
        // Vision's origin is bottom-left.
        func flip(_ p: VNRecognizedPoint) -> CGPoint { CGPoint(x: p.location.x, y: 1 - p.location.y) }
        let lines = bones.compactMap { a, b -> (CGPoint, CGPoint)? in
            guard let p = best.points[a], let q = best.points[b] else { return nil }
            return (flip(p), flip(q))
        }
        return lines.isEmpty ? nil : lines
    }

    /// The sampled frame to show at `time`, if one is close enough.
    static func frame(at time: Double, in frames: [Frame], fps: Double = 15) -> Frame? {
        var lo = 0, hi = frames.count
        while lo < hi {
            let mid = (lo + hi) / 2
            if frames[mid].time < time { lo = mid + 1 } else { hi = mid }
        }
        let near = [lo - 1, lo].compactMap { frames.indices.contains($0) ? frames[$0] : nil }
            .min { abs($0.time - time) < abs($1.time - time) }
        // A gap where nobody was found stays empty rather than freezing an old pose.
        guard let near, abs(near.time - time) <= 1.0 / fps else { return nil }
        return near
    }

    #if DEBUG
    static func selfCheck() {
        let f = [Frame(time: 0, bones: []), Frame(time: 1.0 / 15, bones: []), Frame(time: 1, bones: [])]
        assert(frame(at: 0.06, in: f)?.time == 1.0 / 15)
        assert(frame(at: 0.5, in: f) == nil)
        assert(frame(at: 0.98, in: f)?.time == 1)
        assert(frame(at: 2, in: f) == nil)
        assert(frame(at: 0, in: []) == nil)
    }
    #endif
}
