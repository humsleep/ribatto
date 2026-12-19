import SwiftUI

/// Every match's rallies in one grid, best first. The fourth tab: three read as
/// an app with nothing in it (owner, 2026-12-20). Deliberately lean — the
/// filters, search and multi-select the 2026-10 version carried were why it was
/// cut; selecting, saving and reels stay on the match screen.
struct AllClipsView: View {
    @EnvironmentObject var store: SessionStore
    @AppStorage("rc_lang") private var lang = "en"
    @State private var sort: ClipSort = .best
    @State private var playing: ClipInfo?
    /// Cached: `allClips()` stats every rally's files, and the store republishes
    /// on every render-progress tick while this tab sits in the background.
    @State private var all: [(session: Session, clip: ClipInfo)] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TabHeader(title: L.s("clips_title", lang))
                let items = sorted(all)
                if items.isEmpty {
                    EmptyStateBox {
                        VStack(spacing: 10) {
                            Image(systemName: "film.stack")
                                .font(.system(size: 40, weight: .light))
                                .foregroundStyle(Theme.secondaryText)
                            Text(L.s("all_clips_empty", lang))
                                .font(.subheadline).foregroundStyle(Theme.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                        .padding(32)
                    }
                } else {
                    ScrollView {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(items.count) \(L.s(items.count == 1 ? "clip_one" : "clips", lang))")
                                .font(.subheadline.bold()).foregroundStyle(Theme.secondaryText)
                            Spacer()
                            SortMenu(sort: $sort)
                        }
                        .padding(.horizontal)
                        grid(items)
                            .padding(.horizontal)
                        Color.clear.frame(height: 62)     // clear the tab bar
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .background(Theme.background.ignoresSafeArea())
            .adBanner()
            .sheet(item: $playing) { ClipPlayerSheet(clip: $0) }
            .onAppear { all = store.allClips() }
            .onChange(of: store.sessions) { all = store.allClips() }
        }
    }

    private func grid(_ items: [(session: Session, clip: ClipInfo)]) -> some View {
        // Same shape rules as a match's grid: matches mix wide and vertical
        // clips, and a row is as tall as its tallest card.
        let clips = items.map(\.clip)
        let portrait = clips.filter { OutputFrame($0.orientation).isPortrait }.count * 2 > clips.count
        let shapes = Set(clips.map { OutputFrame($0.orientation) })
        let uniform: CGFloat? = shapes.count > 1 ? (portrait ? OutputFrame.vertical : .landscape).aspectRatio : nil
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: portrait ? 108 : 165), spacing: 10)],
                         spacing: 10) {
            ForEach(items, id: \.clip.id) { item in
                ClipCard(clip: item.clip,
                         showSession: L.dateOnly(item.session.playedAt, lang),
                         uniformAspect: uniform) {
                    playing = item.clip
                }
            }
        }
    }

    /// `ClipSort.precedes` orders inside one match (by index); across matches
    /// "time" means newest match first, then rally order.
    private func sorted(_ all: [(session: Session, clip: ClipInfo)]) -> [(session: Session, clip: ClipInfo)] {
        let byTime: ((session: Session, clip: ClipInfo), (session: Session, clip: ClipInfo)) -> Bool = { a, b in
            a.session.playedAt != b.session.playedAt ? a.session.playedAt > b.session.playedAt
                                                     : a.clip.index < b.clip.index
        }
        return all.sorted { a, b in
            switch sort {
            case .time: return byTime(a, b)
            case .best:
                let sa = a.clip.segment.score ?? -1, sb = b.clip.segment.score ?? -1
                return sa != sb ? sa > sb : byTime(a, b)
            case .favourite:
                let fa = a.clip.segment.isFavourite, fb = b.clip.segment.isFavourite
                return fa != fb ? fa : byTime(a, b)
            }
        }
    }
}
