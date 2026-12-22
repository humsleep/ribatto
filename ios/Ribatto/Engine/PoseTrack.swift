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
        /// The same body's joints, for the hitting arm and its wrist trail.
        var joints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
    }

    enum Side { case left, right }

    /// The user's racket hand, from Settings. Not guessed from the video:
    /// on the test match the off hand's wrist travelled further in 2 of 14
    /// clips (it reaches out in the unit turn; the racket wrist blurs).
    static let leftHandedKey = "rc_left_handed"

    /// Neighbouring samples closer than this (in sample steps) are one
    /// continuous stretch: the decoder may land each sample up to half a step
    /// off, so a 24/25 fps source can space neighbours almost two steps apart.
    private static let joinSteps = 2.1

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
            let body = autoreleasepool { near(in: image) }
            if let body { frames.append(Frame(time: actual.seconds, bones: body.bones, joints: body.joints)) }
            if i % 10 == 9 { await progress(Double(i + 1) / Double(count)) }
        }
        return frames
    }

    /// The tallest confidently seen body, if it is big enough to be the near
    /// player (more than an eighth of the picture's height).
    static func near(in image: CGImage) -> (bones: [(CGPoint, CGPoint)],
                                            joints: [VNHumanBodyPoseObservation.JointName: CGPoint])? {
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
        return lines.isEmpty ? nil : (lines, best.points.mapValues(flip))
    }

    /// Shoulder, elbow, wrist of one side.
    static func arm(_ side: Side) -> [VNHumanBodyPoseObservation.JointName] {
        side == .left ? [.leftShoulder, .leftElbow, .leftWrist] : [.rightShoulder, .rightElbow, .rightWrist]
    }

    /// Where `side`'s wrist was over the last `span` seconds up to the sample
    /// at `time` (pass the drawn frame's own time so the trail ends at its wrist),
    /// split wherever the player was lost so no line jumps across a gap.
    static func trail(at time: Double, in frames: [Frame], side: Side,
                      span: Double = 0.5, fps: Double = 15) -> [[CGPoint]] {
        let wrist = arm(side)[2]
        var runs: [[CGPoint]] = []
        var last: Double?
        for f in frames where f.time > time - span && f.time <= time {
            guard let p = f.joints[wrist] else { last = nil; continue }
            if let l = last, f.time - l <= joinSteps / fps { runs[runs.count - 1].append(p) } else { runs.append([p]) }
            last = f.time
        }
        return runs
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
        // A gap of three samples splits the trail.
        let swing = [0.0, 1, 2, 5].map { i in
            Frame(time: i / 15, bones: [], joints: [.rightWrist: CGPoint(x: i * 0.1, y: 0.5),
                                                   .leftWrist: CGPoint(x: 0.5, y: 0.5 + i * 0.001)])
        }
        assert(trail(at: 5.0 / 15, in: swing, side: .right).map(\.count) == [3, 1])
    }
    #endif
}
