import AVFoundation
import SwiftUI

/// Two of my clips side by side — last week's forehand against this week's.
/// Each is lined up on its own (scrubber, previous/next hit), then both play
/// together at one speed. Free; the pose lines on top are Pro, as in the
/// clip player. Both are muted: two rallies' sound at once is only noise.
struct CompareSheet: View {
    @EnvironmentObject var store: SessionStore
    @EnvironmentObject var pass: ProPass
    @AppStorage("rc_lang") private var lang = "en"
    @Environment(\.dismiss) private var dismiss

    let first: ClipInfo
    @State private var second: ClipInfo?
    /// A StateObject, built once: `State(initialValue:)` ran on every parent
    /// redraw and opened a throwaway AVPlayer each time the store ticked.
    @StateObject private var a: ComparePlayer
    @State private var b: ComparePlayer?
    @State private var playing = false
    @State private var rate: Float = 0.5
    @State private var poseOn = false
    @State private var poseProgress: Double?
    @State private var poseTask: Task<Void, Never>?
    @State private var showPro = false

    init(first: ClipInfo) {
        self.first = first
        _a = StateObject(wrappedValue: ComparePlayer(first))
    }

    var body: some View {
        NavigationStack {
            Group {
                if let b, let second {
                    compare(b, second)
                } else {
                    picker
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(L.s(second == nil ? "compare_pick" : "compare_title", lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .tint(.primary)
                        .accessibilityLabel(L.s("done", lang))
                }
                if second != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(L.s("compare_change", lang)) { pick(nil) }
                            .tint(.primary)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showPro) { ProPassView() }
        // Both ran out on their own: the button goes back to Play.
        .onReceive(NotificationCenter.default.publisher(for: AVPlayerItem.didPlayToEndTimeNotification)) { _ in
            if playing, a.player.rate == 0, (b?.player.rate ?? 0) == 0 { playing = false }
        }
        .onDisappear {
            poseTask?.cancel()
            a.pause(); b?.pause()
        }
    }

    // MARK: Picking the other clip

    /// Every finished clip but this one, newest match first.
    private var candidates: [(Session, [ClipInfo])] {
        store.sessions.sorted { $0.playedAt > $1.playedAt }.compactMap { s in
            let clips = store.clips(of: s).filter { $0.isReady && $0.id != first.id }
            return clips.isEmpty ? nil : (s, clips)
        }
    }

    @ViewBuilder private var picker: some View {
        let groups = candidates
        if groups.isEmpty {
            Text(L.s("compare_none", lang))
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List {
                ForEach(groups, id: \.0.id) { session, clips in
                    Section(L.dateOnly(session.playedAt, lang)) {
                        ForEach(clips) { clip in
                            Button { pick(clip) } label: { row(clip) }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
    }

    private func row(_ clip: ClipInfo) -> some View {
        HStack(spacing: 12) {
            PosterImage(url: clip.thumbURL)
                .frame(width: 96, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("#" + String(clip.number)).font(.headline)
                Text(fmtPos(clip.segment.start) + " · " + fmtDur(clip.duration))
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }

    private func pick(_ clip: ClipInfo?) {
        stop()
        clearPose()
        b?.pause()
        second = clip
        b = clip.map(ComparePlayer.init)
    }

    // MARK: Side by side

    @ViewBuilder private func compare(_ b: ComparePlayer, _ second: ClipInfo) -> some View {
        // Two tall clips sit next to each other; anything wide stacks.
        // 4:5 pairs are larger stacked.
        let sideBySide = OutputFrame(a.clip.orientation) == .vertical
            && OutputFrame(second.orientation) == .vertical
        VStack(spacing: 0) {
            let layout = sideBySide
                ? AnyLayout(HStackLayout(spacing: 4)) : AnyLayout(VStackLayout(spacing: 4))
            layout {
                ComparePane(model: a, label: label(a.clip), onSeek: stop)
                ComparePane(model: b, label: label(second), onSeek: stop)
            }
            .frame(maxHeight: .infinity)
            if let poseProgress {
                Text(L.s("pose_loading", lang) + " \(Int(poseProgress * 100))%")
                    .font(.caption).foregroundStyle(.secondary)
                    .padding(.top, 6)
            } else if a.pose?.isEmpty == true || b.pose?.isEmpty == true {
                Text(L.s("pose_none", lang))
                    .font(.caption).foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
            sharedBar
        }
    }

    private func label(_ clip: ClipInfo) -> String {
        let date = store.sessions.first { $0.id == clip.sessionID }
            .map { L.dateOnly($0.playedAt, lang) + " · " } ?? ""
        return date + "#" + String(clip.number)
    }

    /// Play both, the speed for both, and the pose lines on both.
    private var sharedBar: some View {
        HStack(spacing: 12) {
            Button { playing ? stop() : start() } label: {
                Image(systemName: playing ? "pause.fill" : "play.fill")
                    .font(.title2)
                    .frame(width: 52, height: 44)
            }
            .foregroundStyle(Theme.primaryText)
            .accessibilityLabel(L.s(playing ? "pause" : "play", lang))

            Picker(L.s("speed_title", lang), selection: $rate) {
                Text("1×").tag(Float(1))
                Text("½×").tag(Float(0.5))
                Text("¼×").tag(Float(0.25))
            }
            .pickerStyle(.segmented)
            .onChange(of: rate) { _, r in
                // Only one still running: restarting the finished one broke the alignment.
                for m in [a, b].compactMap({ $0 }) where m.player.rate != 0 { m.player.rate = r }
            }

            Button(action: togglePose) {
                HStack(spacing: 6) {
                    Image(systemName: "figure.tennis")
                        .foregroundStyle(poseOn ? Theme.accent : .primary)
                    if !pass.isPro { ProBadge() }
                }
                .frame(height: 44)
            }
            .accessibilityLabel(L.s("pose_show", lang))
            .accessibilityAddTraits(poseOn ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func start() {
        playing = true
        a.play(rate: rate)
        b?.play(rate: rate)
    }

    private func stop() {
        playing = false
        a.pause()
        b?.pause()
    }

    // MARK: Pose (Pro)

    private func togglePose() {
        guard pass.isPro else { showPro = true; return }
        if poseOn { clearPose(); return }
        guard let b else { return }
        poseOn = true
        poseProgress = 0
        let models = [a, b]
        poseTask = Task {
            for (i, m) in models.enumerated() {
                let frames = await PoseTrack.track(url: m.clip.url) { p in
                    if !Task.isCancelled { poseProgress = (Double(i) + p) / 2 }
                }
                guard !Task.isCancelled else { return }
                m.pose = frames
            }
            poseProgress = nil
        }
    }

    private func clearPose() {
        poseTask?.cancel()
        poseTask = nil
        poseOn = false
        poseProgress = nil
        a.pose = nil
        b?.pose = nil
    }
}

/// One clip's player, its clock and its hits, in the clip file's own seconds.
@MainActor
final class ComparePlayer: ObservableObject {
    let clip: ClipInfo
    let player: AVPlayer
    /// Clip-file seconds of each hit, mapped through the clip's own speed
    /// edits so a slowed clip still lands on the strike.
    let hits: [Double]
    @Published var time: Double = 0
    @Published var duration: Double = 1
    @Published var pose: [PoseTrack.Frame]?
    private var observer: Any?
    /// A drag or a seek in flight: the observer's older time would pull the
    /// handle back, and a second hit tap would jump to the same hit again.
    var holding = false

    init(_ clip: ClipInfo) {
        self.clip = clip
        player = AVPlayer(url: clip.url)
        player.isMuted = true
        let seg = clip.segment
        let map = TimeMap(start: seg.start, end: seg.end, speed: seg.speed ?? 1,
                          spans: seg.spans ?? [], replay: seg.replay)
        hits = (seg.hitTimes ?? []).filter { $0 >= seg.start && $0 <= seg.end }
            .map { map.out(at: $0) }.sorted()
        // Known before the file loads: a hit jump tapped first was clamped to
        // the 1 s placeholder.
        duration = max(map.duration, 0.1)
    }

    func attach() {
        guard observer == nil else { return }
        observer = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1.0 / 30, preferredTimescale: 600), queue: .main) { [weak self] t in
            MainActor.assumeIsolated {
                guard let self, !self.holding else { return }
                self.time = t.seconds
                if let d = self.player.currentItem?.duration.seconds, d.isFinite, d > 0, d != self.duration { self.duration = d }
            }
        }
    }

    func detach() {
        if let observer { player.removeTimeObserver(observer) }
        observer = nil
        player.pause()
    }

    func play(rate: Float) {
        // From the top again once it has run out, like any player.
        if time >= duration - 0.05 { seek(0) }
        player.rate = rate
    }

    func pause() { player.pause() }

    func seek(_ t: Double) {
        let t = min(max(t, 0), duration)
        time = t
        holding = true
        player.seek(to: CMTime(seconds: t, preferredTimescale: 600),
                    toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] done in
            // A superseded seek leaves the newer one to release the hold.
            guard done else { return }
            Task { @MainActor in self?.holding = false }
        }
    }

    /// Just before the previous or next hit, so the swing plays from its start.
    func jump(_ step: Int) {
        let lead = 0.4
        let target = step > 0
            ? hits.first { $0 - lead > time + 0.05 }
            : hits.last { $0 - lead < time - 0.3 }
        if let target { seek(target - lead) }
    }

    #if DEBUG
    static func selfCheck() {
        // A 2× slowed rally: a hit 4 s in lands 8 s into the clip.
        let m = TimeMap(start: 10, end: 20, speed: 0.5)
        assert(abs(m.out(at: 14) - 8) < 0.001)
    }
    #endif
}

private struct ComparePane: View {
    @ObservedObject var model: ComparePlayer
    let label: String
    /// Any hand on the timeline stops the shared playback first.
    let onSeek: () -> Void
    @AppStorage("rc_lang") private var lang = "en"

    var body: some View {
        VStack(spacing: 4) {
            PlayerLayerView(player: model.player)
                .overlay { if let pose = model.pose, !pose.isEmpty { PoseOverlay(player: model.player, frames: pose) } }
                .overlay(alignment: .topLeading) {
                    Text(label)
                        .font(.caption2.bold())
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.black.opacity(0.55), in: Capsule())
                        .padding(6)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack(spacing: 4) {
                hitButton(-1)
                Slider(value: Binding(get: { model.time },
                                      set: { onSeek(); model.seek($0) }),
                       in: 0...max(model.duration, 0.1),
                       onEditingChanged: { model.holding = $0 })
                    .tint(Theme.accent)
                    .accessibilityLabel(L.s("playback_position", lang))
                    .accessibilityValue(fmtPos(model.time))
                hitButton(1)
            }
            .padding(.horizontal, 8)
        }
        .onAppear { model.attach() }
        .onDisappear { model.detach() }
    }

    private func hitButton(_ step: Int) -> some View {
        Button { onSeek(); model.jump(step) } label: {
            Image(systemName: step < 0 ? "backward.end.fill" : "forward.end.fill")
                .frame(width: 44, height: 36)
        }
        .foregroundStyle(Theme.primaryText)
        .disabled(model.hits.isEmpty)
        .accessibilityLabel(L.s(step < 0 ? "prev_hit" : "next_hit", lang))
    }
}
