import Charts
import SwiftUI
import UniformTypeIdentifiers

/// Everything the app knows about how much you've played, derived from the
/// sessions already on disk.
struct SeasonStats {
    var matches = 0
    var rallies = 0
    var totalSeconds = 0.0
    var shots = 0
    /// With where it was, so the record opens the rally it is about.
    var longest: (seconds: Double, date: Date, session: UUID, number: Int)?
    var busiest: (rallies: Int, date: Date)?
    var monthMatches = 0
    var monthRallies = 0
    /// All-time shots per rally — this is a personal record, not a monthly one.
    var avgShots = 0.0
    /// Month-over-month comparison, kept apart from the record above.
    var monthAvgShots = 0.0
    var prevAvgShots = 0.0
    var monthSeconds = 0.0
    /// Courts played at, most visited first.
    var places: [(name: String, visits: Int, rallies: Int)] = []
    /// Rallies per month, oldest first, always 6 entries.
    var monthly: [(month: Date, rallies: Int, matches: Int)] = []
    /// Strikes per minute of play, all time.
    var tempo: Double = 0

    /// Only meaningful when both months actually have rallies; otherwise a
    /// quiet month reads as a collapse in form.
    var avgTrend: Double {
        (prevAvgShots > 0 && monthAvgShots > 0) ? monthAvgShots - prevAvgShots : 0
    }
}

/// Where the season's longest rally is, to open it.
private struct LongestRally: Hashable {
    let session: UUID
    let number: Int
}

struct StatsView: View {
    @EnvironmentObject var store: SessionStore
    @AppStorage("rc_lang") private var lang = "en"
    /// The empty state's way out: the season fills from imported matches.
    var openLibrary: () -> Void = {}
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var shareURL: URL?
    @State private var building = false

    private var stats: SeasonStats { Self.compute(store: store) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
            // Share sits in the header, like Fitness: as a full-width button at
            // the end of the list it rested under the floating tab bar.
            TabHeader(title: L.s("season", lang)) {
                if !store.sessions.isEmpty {
                    Button {
                        Task { await makeCard(stats) }
                    } label: {
                        if building {
                            ProgressView().controlSize(.small)
                        } else {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3.weight(.semibold))
                        }
                    }
                    .tint(Theme.primaryText)
                    .disabled(building)
                    .accessibilityLabel(L.s("share_card", lang))
                }
            }
            Group {
                if store.sessions.isEmpty {
                    EmptyStateBox {
                        VStack(spacing: 10) {
                            Image(systemName: "chart.bar")
                                .font(.system(size: 40, weight: .light))
                                .foregroundStyle(Theme.secondaryText)
                            Text(L.s("stats_empty", lang))
                                .font(.subheadline).foregroundStyle(Theme.secondaryText)
                                .multilineTextAlignment(.center)
                            Button(action: openLibrary) {
                                Label(L.s("library", lang), systemImage: "rectangle.stack")
                            }
                            .rcPrimary()
                            .padding(.top, 6)
                        }
                        .padding(32)
                    }
                } else {
                    content
                }
            }
            }
            .toolbar(.hidden, for: .navigationBar)
            .adBanner()
            .navigationDestination(for: LongestRally.self) { target in
                SessionDetailView(sessionID: target.session, openNumber: target.number)
            }
        }
    }

    private var content: some View {
        let s = stats
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                card {
                    sectionHeader(L.s("this_month", lang))
                    HStack(spacing: 22) {
                        big(String(s.monthMatches), L.s("matches", lang))
                        big(String(s.monthRallies), L.s("rallies", lang))
                        big(fmtDur(s.monthSeconds), L.s("total", lang))
                    }
                }

                MonthReelCard()

                card {
                    sectionHeader(L.s("activity", lang))
                    activityChart(s)
                }

                if let l = s.longest {
                    card {
                        sectionHeader(L.s("records", lang))
                        // A record you can watch: it opens the match and
                        // plays that rally.
                        NavigationLink(value: LongestRally(session: l.session,
                                                           number: l.number)) {
                            HStack(spacing: 6) {
                                record("flame.fill", L.s("rec_longest", lang),
                                       fmtLen(l.seconds, lang),
                                       L.dateOnly(l.date, lang))
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.secondaryText)
                                    .dynamicTypeSize(...DynamicTypeSize.large)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(L.s("rec_play_hint", lang))
                        if let b = s.busiest {
                            record("chart.bar.fill", L.s("rec_busiest", lang),
                                   String(b.rallies), L.dateOnly(b.date, lang))
                        }
                        // The trend compares this month with last, so the
                        // figure beside it has to be this month's too. Pairing
                        // it with the all-time average read as the record
                        // itself having moved.
                        record("figure.tennis", L.s("rec_avg", lang),
                               String(format: "%.1f", s.monthAvgShots > 0 ? s.monthAvgShots
                                                                          : s.avgShots),
                               s.avgTrend == 0 ? "" :
                                   String(format: "%@%.1f", s.avgTrend > 0 ? "+" : "", s.avgTrend))
                    }
                }

                if !s.places.isEmpty {
                    card {
                        sectionHeader(L.s("courts", lang))
                        ForEach(s.places.prefix(6), id: \.name) { place in
                            statRow(icon: "mappin.and.ellipse", name: place.name) {
                                Text(String(format: L.s(place.visits == 1 ? "visits_one" : "visits_fmt", lang), place.visits))
                                    .font(.caption).foregroundStyle(Theme.secondaryText)
                                    .lineLimit(1)
                            }
                        }
                    }
                }

                card {
                    sectionHeader(L.s("all_time", lang))
                    HStack(spacing: 22) {
                        big(String(s.matches), L.s("matches", lang))
                        big(String(s.rallies), L.s("rallies", lang))
                        big(String(s.shots), L.s("shots", lang))
                        if s.tempo > 0 {
                            big(String(Int(s.tempo.rounded())), L.s("tempo", lang))
                        }
                    }
                }

            }
            .padding()
            .padding(.bottom, 62)     // clear the floating tab bar
        }
        .sheet(item: Binding(get: { shareURL.map(ShareItem.init) },
                             set: { if $0 == nil { shareURL = nil } })) { item in
            ShareSheet(url: item.url)
        }
    }

    // MARK: - Pieces

    /// Six-month rally count, the fitness-app "am I playing enough?" glance.
    private func activityChart(_ s: SeasonStats) -> some View {
        let current = Calendar.current.startOfMonth(for: Date())
        return Chart(s.monthly, id: \.month) { entry in
            BarMark(
                x: .value("month", monthLabel(entry.month)),
                y: .value("rallies", entry.rallies)
            )
            // Data, not a control: court, with the current month at full strength.
            // surfaceHigh on the card was 1.28:1 and the past months vanished.
            .foregroundStyle(entry.month == current ? Theme.court : Theme.court.opacity(0.35))
            .cornerRadius(5)
            .annotation(position: .top, spacing: 4) {
                if entry.rallies > 0 {
                    Text(String(entry.rallies))
                        .font(.caption2.bold().monospacedDigit())
                        .foregroundStyle(entry.month == current ? Color.primary : Theme.secondaryText)
                }
            }
        }
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel().font(.caption2).foregroundStyle(Theme.secondaryText)
            }
        }
        // Axis labels are chrome sized to the bars beneath them. Left to scale
        // they merged into one run and no longer sat under their own bar.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .frame(height: 130)
        .padding(.top, 4)
    }

    private func monthLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = L.locale(lang)
        f.setLocalizedDateFormatFromTemplate("MMM")
        return f.string(from: date)
    }

    private func card<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Theme.surface,
                        in: RoundedRectangle(cornerRadius: 16))
    }

    private func big(_ value: String, _ label: String) -> some View {
        let number = Text(value)
            .font(.system(.title, weight: .heavy).width(.compressed).monospacedDigit())
            .lineLimit(1).minimumScaleFactor(0.6)
        let unit = Text(label)
            .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.secondaryText)
            .lineLimit(1).minimumScaleFactor(0.7)
        // Always the label under the number. Beside it where it fitted and
        // under it where it did not left one row in two layouts ("3 / Matches"
        // next to "22 Rallies").
        return VStack(alignment: .leading, spacing: 0) { number; unit }
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Sentence case, no tracking: the same shape in all nine languages.
    private func sectionHeader(_ title: String) -> some View {
        Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.secondaryText)
    }

    /// A name on the left and a value on the right, stacked once the text is
    /// big enough that they would fight for the same width.
    @ViewBuilder
    private func statRow<V: View>(icon: String, name: String,
                                  @ViewBuilder value: () -> V) -> some View {
        HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
            // The glyph scales with Dynamic Type but its column does not, so at
            // accessibility sizes it drew well outside the 22pt frame and over
            // the label beside it. It is decorative, so it is capped rather
            // than given the width it asks for.
            Image(systemName: icon).foregroundStyle(Theme.secondaryText)
                .dynamicTypeSize(...DynamicTypeSize.large)
                .frame(width: 22)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    // Vertical too: side by side the score itself truncated
                    // once the name had the width it needed.
                    VStack(alignment: .leading, spacing: 2) { value() }
                }
                Spacer(minLength: 0)
            } else {
                Text(name).font(.subheadline).lineLimit(1)
                Spacer(minLength: 8)
                value()
            }
        }
    }

    private func record(_ icon: String, _ title: String,
                        _ value: String, _ sub: String) -> some View {
        // At accessibility sizes the label wraps to several lines and the row
        // stacks: side by side the icon ended up drawn over the second line and
        // the value column took the width the name needed.
        let stacked = typeSize.isAccessibilitySize
        return HStack(alignment: stacked ? .top : .center, spacing: 11) {
            // The glyph scales with Dynamic Type but its column does not, so at
            // accessibility sizes it drew well outside the 22pt frame and over
            // the label beside it. It is decorative, so it is capped rather
            // than given the width it asks for.
            Image(systemName: icon).foregroundStyle(Theme.secondaryText)
                .dynamicTypeSize(...DynamicTypeSize.large)
                .frame(width: 22)
            if stacked {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline)
                    HStack(spacing: 8) {
                        Text(value).font(.title3.weight(.bold).width(.condensed).monospacedDigit())
                        if !sub.isEmpty {
                            Text(sub).font(.caption2).foregroundStyle(Theme.secondaryText)
                        }
                    }
                }
                Spacer(minLength: 0)
            } else {
                Text(title).font(.subheadline)
                Spacer(minLength: 8)
                Text(value).font(.title3.weight(.bold).width(.condensed).monospacedDigit())
                if !sub.isEmpty {
                    Text(sub).font(.caption2).foregroundStyle(Theme.secondaryText)
                }
            }
        }
    }

    // MARK: - Instagram-ready card

    @MainActor
    private func makeCard(_ s: SeasonStats) async {
        building = true
        defer { building = false }
        // the newest match's poster becomes the backdrop — the card is about
        // the user's own season, so it should look like it
        let poster = store.sessions.first.flatMap {
            PosterCache.load(store.posterURL($0))
        }
        let renderer = ImageRenderer(
            content: ShareCard(stats: s, lang: lang, poster: poster))
        renderer.scale = 1   // the card is already 1080x1350 points
        guard let img = renderer.uiImage,
              let data = img.pngData() else { return }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ribatto-season.png")
        // A fixed path plus a swallowed failure meant a full disk shared last
        // month's card as this month's.
        guard (try? data.write(to: url)) != nil else { return }
        shareURL = url
    }
}

/// 4:5 card — the aspect Instagram feed posts keep at full size.
/// Mirrors every section of the Season screen so the shared image matches
/// what the user is looking at.
private struct ShareCard: View {
    let stats: SeasonStats
    let lang: String
    var poster: UIImage? = nil

    private let accent = Theme.accent
    /// The app's own volt: the card is the image people post.
    private let lime = Theme.accent
    private var dim: Color { .white.opacity(0.55) }
    /// Letter-spacing looks right on Latin but breaks Korean/Japanese words.
    private var isLatin: Bool { lang == "en" }
    private func track(_ v: CGFloat) -> CGFloat { isLatin ? v : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Spacer(minLength: 24)
            hero
            Spacer().frame(height: 46)
            monthRow
            if stats.longest != nil {
                Spacer().frame(height: 22)
                records
            }
            Spacer(minLength: 24)
            footer
        }
        .padding(64)
        .frame(width: 1080, height: 1350)
        .background(background)
        .environment(\.colorScheme, .dark)
        .foregroundStyle(.white)
    }

    // MARK: - Sections

    private var header: some View {
        HStack(spacing: 14) {
            mark
            Text("RIBATTO")
                .font(.system(size: 25, weight: .black, design: .rounded))
                .tracking(3)
            Spacer()
            Text(L.dateOnly(Date(), lang))
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(dim)
        }
    }

    /// The app mark: a ball with its rally trail.
    private var mark: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .trim(from: 0.30, to: 0.70)
                    .stroke(accent.opacity(0.95 - Double(i) * 0.32),
                            style: StrokeStyle(lineWidth: 5 - CGFloat(i), lineCap: .round))
                    .frame(width: 34 + CGFloat(i) * 15, height: 34 + CGFloat(i) * 15)
            }
            Circle()
                .fill(LinearGradient(colors: [.white, lime],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 26, height: 26)
                .offset(x: 5)
        }
        .frame(width: 66, height: 66)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L.s("this_month", lang).uppercased())
                .font(.system(size: 22, weight: .heavy))
                .tracking(track(5))
                .foregroundStyle(accent)
            Text(String(stats.monthRallies))
                .font(.system(size: 176, weight: .black, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(colors: [.white, lime],
                                   startPoint: .top, endPoint: .bottom))
            Text(L.s("rallies", lang).uppercased())
                .font(.system(size: 30, weight: .heavy))
                .tracking(track(6))
                .foregroundStyle(dim)
        }
    }

    private var monthRow: some View {
        HStack(spacing: 14) {
            pill(String(stats.monthMatches), L.s("matches", lang))
            // This row sits under the THIS MONTH heading; the all-time total
            // here told everyone who saw the card that a 40-minute month was
            // thirty hours.
            pill(fmtDur(stats.monthSeconds), L.s("total", lang))
            if let l = stats.longest {
                pill(fmtLen(l.seconds, lang), L.s("longest", lang))
            }
        }
    }

    private var records: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L.s("records", lang).uppercased())
                .font(.system(size: 19, weight: .heavy))
                .tracking(track(4))
                .foregroundStyle(dim)
            if let l = stats.longest {
                line("flame.fill", L.s("rec_longest", lang),
                     fmtLen(l.seconds, lang))
            }
            if let b = stats.busiest {
                line("chart.bar.fill", L.s("rec_busiest", lang), String(b.rallies))
            }
            line("figure.tennis", L.s("rec_avg", lang),
                 String(format: "%.1f", stats.avgShots),
                 trend: stats.avgTrend)
        }
        .padding(28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26)
            .strokeBorder(.white.opacity(0.08), lineWidth: 1))
    }

    private var footer: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L.s("all_time", lang).uppercased())
                    .font(.system(size: 17, weight: .heavy))
                    .tracking(track(3))
                    .foregroundStyle(dim)
                Text("\(String(stats.matches)) \(L.s("matches", lang))  ·  "
                     + "\(String(stats.rallies)) \(L.s("rallies", lang))  ·  "
                     + "\(String(stats.shots)) \(L.s("shots", lang))")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
            }
            Spacer()
            // The name, not a web address the app does not own.
            Text("Ribatto")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white.opacity(0.30))
        }
    }

    // MARK: - Pieces

    private func pill(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.system(size: 46, weight: .black, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(dim)
                .lineLimit(1)
        }
        .padding(.horizontal, 24).padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 22))
    }

    private func line(_ icon: String, _ title: String, _ value: String,
                      trend: Double = 0) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(accent)
                .frame(width: 34)
            Text(title).font(.system(size: 26, weight: .medium))
            Spacer()
            if trend != 0 {
                Text(String(format: "%@%.1f", trend > 0 ? "+" : "", trend))
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(trend > 0 ? accent : Theme.warning)
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background((trend > 0 ? accent : Theme.warning).opacity(0.15),
                                in: Capsule())
            }
            Text(value)
                .font(.system(size: 32, weight: .black, design: .rounded))
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Theme.surface, Theme.background],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            if let poster {
                Image(uiImage: poster)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1080, height: 1350)
                    .blur(radius: 9)
                    .opacity(0.55)
                    .clipped()
                // scrim: keeps the photo readable underneath the numbers
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.55), location: 0.00),
                    .init(color: .black.opacity(0.30), location: 0.30),
                    .init(color: .black.opacity(0.78), location: 0.72),
                    .init(color: .black.opacity(0.92), location: 1.00),
                ], startPoint: .top, endPoint: .bottom)
            }

            RadialGradient(colors: [accent.opacity(poster == nil ? 0.30 : 0.18), .clear],
                           center: .init(x: 0.16, y: 0.30),
                           startRadius: 20, endRadius: 760)
            RadialGradient(colors: [lime.opacity(0.12), .clear],
                           center: .init(x: 0.95, y: 0.92),
                           startRadius: 20, endRadius: 620)
        }
    }
}

private struct ShareItem: Identifiable {
    let url: URL
    var id: String { url.path }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// MARK: - Aggregation

extension StatsView {
    static func compute(store: SessionStore) -> SeasonStats {
        var s = SeasonStats()
        let cal = Calendar.current
        let now = Date()
        var monthShots = 0, monthRallyCount = 0
        var prevShots = 0, prevRallyCount = 0

        var tempoSum = 0.0, tempoCount = 0

        // From the detected rallies, not the clip files: "free up clip files"
        // keeps the record, and a match it emptied used to drop out of the season.
        for session in store.sessions {
            let segs = session.segments ?? []
            guard !segs.isEmpty else { continue }
            for t in segs.compactMap(\.tempo) {
                tempoSum += t; tempoCount += 1
            }
            s.matches += 1
            s.rallies += segs.count
            let secs = segs.reduce(0) { $0 + $1.duration }
            let hits = segs.reduce(0) { $0 + $1.hits }
            s.totalSeconds += secs
            s.shots += hits

            // A 60 s+ block is usually several points the detector joined;
            // as a "personal record" it was a number the user never played.
            if let i = segs.indices.filter({ !segs[$0].looksMerged })
                .max(by: { segs[$0].duration < segs[$1].duration }),
               segs[i].duration > (s.longest?.seconds ?? 0) {
                // The clip's own number, as ClipInfo gives it, so the record
                // still opens that rally.
                s.longest = (segs[i].duration, session.playedAt, session.id, segs[i].number ?? i + 1)
            }
            if segs.count > (s.busiest?.rallies ?? 0) {
                s.busiest = (segs.count, session.playedAt)
            }

            if cal.isDate(session.playedAt, equalTo: now, toGranularity: .month) {
                s.monthMatches += 1
                s.monthRallies += segs.count
                s.monthSeconds += secs
                monthShots += hits
                monthRallyCount += segs.count
            } else if let prev = cal.date(byAdding: .month, value: -1, to: now),
                      cal.isDate(session.playedAt, equalTo: prev, toGranularity: .month) {
                prevShots += hits
                prevRallyCount += segs.count
            }
        }
        // last six months of activity, zero-filled so the chart keeps its shape
        let months: [Date] = (0..<6).reversed().compactMap {
            cal.date(byAdding: .month, value: -$0, to: cal.startOfMonth(for: now))
        }
        var tally: [Date: (rallies: Int, matches: Int)] = [:]
        for session in store.sessions {
            let key = cal.startOfMonth(for: session.playedAt)
            let clips = session.segments?.count ?? 0
            guard clips > 0 else { continue }
            let cur = tally[key] ?? (0, 0)
            tally[key] = (cur.rallies + clips, cur.matches + 1)
        }
        s.monthly = months.map {
            let t = tally[$0] ?? (0, 0)
            return (month: $0, rallies: t.rallies, matches: t.matches)
        }

        // where the season was played
        var byPlace: [String: (visits: Int, rallies: Int)] = [:]
        for session in store.sessions {
            guard let place = session.placeName else { continue }
            let clips = session.segments?.count ?? 0
            guard clips > 0 else { continue }
            let current = byPlace[place] ?? (0, 0)
            byPlace[place] = (current.visits + 1, current.rallies + clips)
        }
        s.places = byPlace
            .map { (name: $0.key, visits: $0.value.visits, rallies: $0.value.rallies) }
            .sorted { ($0.visits, $0.rallies) > ($1.visits, $1.rallies) }

        s.avgShots = s.rallies > 0 ? Double(s.shots) / Double(s.rallies) : 0
        s.monthAvgShots = monthRallyCount > 0 ? Double(monthShots) / Double(monthRallyCount) : 0
        s.prevAvgShots = prevRallyCount > 0 ? Double(prevShots) / Double(prevRallyCount) : 0
        s.tempo = tempoCount > 0 ? tempoSum / Double(tempoCount) : 0
        return s
    }
}


private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        self.date(from: dateComponents([.year, .month], from: date)) ?? date
    }
}
