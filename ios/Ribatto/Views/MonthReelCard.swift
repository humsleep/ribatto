import SwiftUI

/// "November in 30 seconds": each match's best rally from one month, at most
/// five matches, played in order, opening on the month's totals. Through the
/// 14th it looks back at last month — a month is worth a reel once it is
/// over — and after that at the month under way. Hidden until a month has
/// two matches with a finished clip.
struct MonthReelCard: View {
    @EnvironmentObject var store: SessionStore
    @AppStorage("rc_lang") private var lang = "en"
    @State private var request: ReelRequest?
    @State private var line: String?
    @State private var plan: Plan?

    struct Plan {
        let month: Date
        let sessions: [Session]
        let pairs: [(session: Session, clip: ClipInfo)]
        let previousMatches: Int
    }

    /// Which month the card is about, given today.
    static func month(for now: Date, calendar: Calendar = .current) -> Date {
        let start = calendar.dateInterval(of: .month, for: now)!.start
        return calendar.component(.day, from: now) <= 14
            ? calendar.date(byAdding: .month, value: -1, to: start)! : start
    }

    /// Lists clip files on disk, so it runs when the sessions change — not on
    /// every progress tick that redraws the season tab.
    private func makePlan() -> Plan? {
        let cal = Calendar.current
        let month = Self.month(for: Date())
        let inMonth = store.sessions.filter { cal.isDate($0.playedAt, equalTo: month, toGranularity: .month) }
        let prev = cal.date(byAdding: .month, value: -1, to: month)!
        // One rally per match: its best finished clip, long enough to be a point.
        let best = inMonth.compactMap { s -> (session: Session, clip: ClipInfo)? in
            store.clips(of: s).filter { $0.isReady && $0.duration >= 6 }
                .max { ($0.segment.score ?? 0, $0.duration) < ($1.segment.score ?? 0, $1.duration) }
                .map { (s, $0) }
        }
        let picked = best.sorted { ($0.clip.segment.score ?? 0) > ($1.clip.segment.score ?? 0) }
            .prefix(5).sorted { $0.session.playedAt < $1.session.playedAt }
        guard picked.count >= 2 else { return nil }
        return Plan(month: month, sessions: inMonth, pairs: Array(picked),
                    previousMatches: store.sessions.filter {
                        cal.isDate($0.playedAt, equalTo: prev, toGranularity: .month) }.count)
    }

    private func monthName(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = L.locale(lang)
        f.setLocalizedDateFormatFromTemplate("LLLL")
        return f.string(from: d)
    }

    /// What the plan depends on: the month, and each session's rallies and
    /// whether it is still busy (a clip may have just finished).
    private var planKey: String {
        Self.month(for: Date()).description + store.sessions.map {
            "\($0.id)\($0.segments?.count ?? 0)\(store.isBusy($0.id))" }.joined()
    }

    var body: some View {
        content.task(id: planKey) { plan = makePlan() }
    }

    @ViewBuilder private var content: some View {
        if let plan {
            let name = monthName(plan.month)
            let rallies = plan.sessions.reduce(0) { $0 + ($1.segments?.count ?? 0) }
            VStack(alignment: .leading, spacing: 10) {
                Text(String(format: L.s("month_reel_title", lang), name))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.secondaryText)
                if let line {
                    Text(line)
                        .font(.subheadline).foregroundStyle(Theme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    request = ReelRequest(pairs: plan.pairs, pace: .hook, keepOrder: true,
                                          hook: (String(format: L.s("month_hook_fmt", lang), name,
                                                        plan.sessions.count, rallies)
                                                    .uppercased(with: L.locale(lang)), nil))
                } label: {
                    Label(L.s("month_reel_make", lang), systemImage: "sparkles.tv")
                        .frame(maxWidth: .infinity)
                }
                .rcPrimary()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
            .task(id: lang + plan.sessions.map(\.id.uuidString).joined()) {
                let t = await MatchRecap.writeMonth(plan.sessions, previousMonthMatches: plan.previousMatches, lang: lang)
                guard !Task.isCancelled else { return }
                line = t
            }
            .sheet(item: $request) { ReelSheet(request: $0) }
        }
    }
}
