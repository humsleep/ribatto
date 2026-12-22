import AVFoundation
import SwiftUI
import UIKit

/// Bare `AVPlayerLayer` in a SwiftUI view.
///
/// `VideoPlayer` brings its own controls, and scaling that view for zoom scales
/// the controls with it. Owning the layer keeps the picture zoomable while the
/// controls below stay put at their normal size.
///
/// Also the session screen's hero, which fills its card (`.resizeAspectFill`)
/// and lays the poster underneath. The host is transparent for that reason:
/// black, it hid the poster behind an empty box until the first frame decoded,
/// which for an iCloud original is seconds. `ZoomableVideo` paints its own
/// black behind it.
struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer
    var gravity: AVLayerVideoGravity = .resizeAspect

    final class Host: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }

    func makeUIView(context: Context) -> Host {
        let v = Host()
        v.backgroundColor = .clear
        v.playerLayer.player = player
        v.playerLayer.videoGravity = gravity
        return v
    }

    func updateUIView(_ v: Host, context: Context) {
        if v.playerLayer.player !== player { v.playerLayer.player = player }
    }
}

/// Video with pinch-to-zoom, drag-to-pan, and a compact control row.
struct ZoomableVideo: View {
    @AppStorage("rc_lang") private var lang = "en"
    let player: AVPlayer
    /// Rally start times in the file. Non-empty adds previous/next rally
    /// buttons and "3 / 12": reviewing a match means jumping point to point.
    var marks: [Double] = []
    /// The near player's body lines (clip player, Pro). Drawn under the zoom
    /// so they stay on the body when the picture is pinched.
    var pose: [PoseTrack.Frame]? = nil

    @State private var zoom: CGFloat = 1
    @State private var committedZoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var committedPan: CGSize = .zero
    @State private var playing = true
    @State private var time: Double = 0
    @State private var duration: Double = 1
    @State private var scrubbing = false
    @State private var observer: Any?
    /// The player the observer was added to. Callers swap `player` under a
    /// mounted view (trim, delete, reel rebuild); removing the old observer from
    /// the new player raises an AVFoundation exception and kills the app.
    @State private var observed: AVPlayer?
    /// Shown once per install, not once per view. Rotating the phone tears
    /// down the landscape player and builds the portrait one, so a per-view
    /// flag put the hint back on screen after every turn.
    @AppStorage("rc_zoom_hint_seen") private var hintSeen = false
    @State private var showHint = false

    private let maxZoom: CGFloat = 5

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                PlayerLayerView(player: player)
                    .overlay { if let pose { PoseOverlay(player: player, frames: pose) } }
                    .scaleEffect(zoom)
                    .offset(x: pan.width, y: pan.height)
                    .clipped()
                    .contentShape(Rectangle())
                    .gesture(zoomGesture(in: geo.size).simultaneously(with: panGesture(in: geo.size)))
                    .onTapGesture(count: 2) { resetZoom() }
                    .overlay(alignment: .top) { zoomBadge }
            }
            controls
        }
        .background(Color.black)
        .onAppear {
            attach()
            if !hintSeen { showHint = true; hintSeen = true }
        }
        .onDisappear { detach() }
        .onChange(of: ObjectIdentifier(player)) { _, _ in
            detach()
            duration = 1; time = 0
            attach()
        }
    }

    // MARK: Gestures

    private func zoomGesture(in size: CGSize) -> some Gesture {
        MagnifyGesture()
            .onChanged { v in
                zoom = min(max(committedZoom * v.magnification, 1), maxZoom)
                pan = clamp(committedPan, in: size)
            }
            .onEnded { _ in
                committedZoom = zoom
                if zoom <= 1.01 { resetZoom() } else { committedPan = clamp(pan, in: size) }
            }
    }

    /// Panning is only meaningful once zoomed in, and never far enough to drag
    /// the picture off its own frame.
    private func panGesture(in size: CGSize) -> some Gesture {
        DragGesture()
            .onChanged { v in
                guard zoom > 1.01 else { return }
                pan = clamp(CGSize(width: committedPan.width + v.translation.width,
                                   height: committedPan.height + v.translation.height),
                            in: size)
            }
            .onEnded { _ in committedPan = pan }
    }

    private func clamp(_ offset: CGSize, in size: CGSize) -> CGSize {
        guard zoom > 1 else { return .zero }
        let slackX = size.width * (zoom - 1) / 2
        let slackY = size.height * (zoom - 1) / 2
        return CGSize(width: min(max(offset.width, -slackX), slackX),
                      height: min(max(offset.height, -slackY), slackY))
    }

    private func resetZoom() {
        withAnimation(.easeOut(duration: 0.2)) {
            zoom = 1; committedZoom = 1; pan = .zero; committedPan = .zero
        }
    }

    /// The hint has to sit over the picture, which can be any colour, so it
    /// carries its own backing and gets out of the way on its own.
    @ViewBuilder private var zoomBadge: some View {
        if zoom > 1.01 {
            pill(String(format: "%.1f×", zoom))
        } else if showHint {
            pill(L.s("zoom_hint", lang))
                .transition(.opacity)
                .task {
                    try? await Task.sleep(for: .seconds(4))
                    withAnimation(.easeOut(duration: 0.4)) { showHint = false }
                }
        }
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.caption2.bold())
            // It floats over the picture; unbounded it covered half the rally.
            .dynamicTypeSize(...DynamicTypeSize.large)
            .foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(.black.opacity(0.55), in: Capsule())
            .padding(.top, 8)
    }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: 6) {
            Slider(value: Binding(
                get: { time },
                set: { v in
                    time = v
                    player.seek(to: CMTime(seconds: v, preferredTimescale: 600),
                                toleranceBefore: .zero, toleranceAfter: .zero)
                }),
                in: 0...max(duration, 0.1),
                onEditingChanged: { scrubbing = $0 })
            .tint(Theme.accent)
            // Unlabelled, VoiceOver read the scrubber as a bare percentage.
            .accessibilityLabel(L.s("playback_position", lang))
            .accessibilityValue(fmtPos(time))

            HStack {
                Text(fmtPos(time))
                Spacer()
                if !marks.isEmpty { skipButton(-1) }
                Button {
                    playing.toggle()
                    playing ? player.play() : player.pause()
                } label: {
                    // The one control used every time: 44pt was easy to miss
                    // between the two times.
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .font(.title)
                        .frame(width: 60, height: 48)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(Theme.primaryText)
                if !marks.isEmpty { skipButton(1) }
                Spacer()
                Text(fmtPos(duration))
            }
            .font(.caption2.monospacedDigit())
            // A timestamp is five characters wide and shares its row with the
            // play button. Unbounded it wrapped into "0" over "0:04" at the
            // largest setting — a clock that cannot be read is worse than a
            // small one, and the button keeps a 44pt target regardless.
            .dynamicTypeSize(...DynamicTypeSize.large)
            .foregroundStyle(.secondary)
            if !marks.isEmpty {
                Text(String(format: L.s("rally_of_fmt", lang), rallyIndex + 1, marks.count))
                    .font(.caption.bold().monospacedDigit())
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    /// The rally the playhead is in.
    private var rallyIndex: Int {
        max(0, (marks.lastIndex { $0 <= time + 0.05 }) ?? 0)
    }

    /// Back goes to this rally's start, or the one before when already near it
    /// — the convention of every track-skip button.
    private func skipButton(_ step: Int) -> some View {
        Button {
            var i = rallyIndex + step
            if step < 0, time - marks[rallyIndex] > 1.5 { i = rallyIndex }
            guard marks.indices.contains(i) else { return }
            time = marks[i]
            player.seek(to: CMTime(seconds: marks[i], preferredTimescale: 600),
                        toleranceBefore: .zero, toleranceAfter: .zero)
        } label: {
            Image(systemName: step < 0 ? "backward.end.fill" : "forward.end.fill")
                .font(.body)
                .frame(width: 44, height: 34)
        }
        .foregroundStyle(Theme.primaryText)
        .accessibilityLabel(L.s(step < 0 ? "prev_rally" : "next_rally", lang))
    }

    private func attach() {
        // Loaded asynchronously. The synchronous `asset.duration` blocks the
        // caller until the asset has parsed, which on the main thread means a
        // frozen player for anything slower than a local file — an iCloud-backed
        // original, or a large one still being written.
        if let item = player.currentItem {
            Task {
                if let d = try? await item.asset.load(.duration).seconds,
                   d.isFinite, d > 0 {
                    await MainActor.run { duration = d }
                }
            }
        }
        observed = player
        observer = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.1, preferredTimescale: 600), queue: .main) { t in
            guard !scrubbing else { return }
            time = t.seconds
            if duration <= 1,
               let d = player.currentItem?.duration.seconds, d.isFinite, d > 0 {
                duration = d
            }
        }
        player.play()
    }

    private func detach() {
        if let observer, let observed { observed.removeTimeObserver(observer) }
        observer = nil
        observed?.pause()
        observed = nil
    }
}

/// Draws `PoseTrack` lines over the picture, following the player's clock
/// every display frame (the 0.1 s time observer is too coarse for a swing).
/// The body is white; the racket arm (Settings' hand) and the dotted path
/// its wrist just travelled are in the accent, so the swing reads at a glance.
struct PoseOverlay: View {
    let player: AVPlayer
    let frames: [PoseTrack.Frame]
    @AppStorage(PoseTrack.leftHandedKey) private var leftHanded = false

    var body: some View {
        // The lines change at 15 fps; 30 is plenty and keeps ProMotion from idling at 120.
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { _ in
            Canvas { ctx, size in
                let now = player.currentTime().seconds
                guard let item = player.currentItem,
                      let frame = PoseTrack.frame(at: now, in: frames) else { return }
                // Where the aspect-fit picture sits inside the view.
                let video = item.presentationSize
                guard video.width > 0, video.height > 0 else { return }
                let rect = AVMakeRect(aspectRatio: video, insideRect: CGRect(origin: .zero, size: size))
                func pt(_ p: CGPoint) -> CGPoint {
                    CGPoint(x: rect.minX + p.x * rect.width, y: rect.minY + p.y * rect.height)
                }
                let width = max(2, rect.height / 200)
                var path = Path()
                for (a, b) in frame.bones {
                    path.move(to: pt(a))
                    path.addLine(to: pt(b))
                }
                ctx.stroke(path, with: .color(.white.opacity(0.85)),
                           style: StrokeStyle(lineWidth: width, lineCap: .round))
                let side: PoseTrack.Side = leftHanded ? .left : .right
                var trail = Path()
                for run in PoseTrack.trail(at: frame.time, in: frames, side: side) where run.count > 1 {
                    trail.addLines(run.map(pt))
                }
                // Zero-length dashes with round caps draw as dots.
                ctx.stroke(trail, with: .color(Theme.accent),
                           style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round,
                                              dash: [0, width * 2.5]))
                var arm = Path()
                let joints = PoseTrack.arm(side).map { frame.joints[$0] }
                for (a, b) in zip(joints, joints.dropFirst()) {
                    guard let a, let b else { continue }
                    arm.move(to: pt(a))
                    arm.addLine(to: pt(b))
                }
                ctx.stroke(arm, with: .color(Theme.accent),
                           style: StrokeStyle(lineWidth: width * 1.6, lineCap: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
