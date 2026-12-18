import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// A two-sentence match recap written by Apple's on-device model.
///
/// The numbers are worked out here and handed over as facts; the model only
/// words them. Left to read raw rallies it invented scores and winners, which
/// an audio-only detector cannot know. Shot counts are left out on purpose:
/// a neighbouring court's hits inflate them.
enum MatchRecap {
    /// What the recap may say, in plain English lines. Empty when there is
    /// too little to say anything true.
    static func facts(_ session: Session) -> [String] {
        // Count and play time from every rally, as the summary line above the
        // card does; "longest", the crowd and the trend from single rallies
        // only, since a joined block is not one point.
        let all = session.segments ?? []
        let rallies = all.filter { !$0.looksMerged }
        guard all.count >= 2, !rallies.isEmpty, session.duration.isFinite else { return [] }
        let play = all.reduce(0) { $0 + $1.duration }
        var out = [
            "Video length: \(spoken(session.duration))",
            "Rallies found: \(all.count)",
            "Time in actual play: \(spoken(play))"
                + (session.duration > 0 ? " (\(Int((play / session.duration * 100).rounded()))% of the video)" : ""),
        ]
        if let long = rallies.max(by: { $0.duration < $1.duration }) {
            out.append("Longest rally: \(spoken(long.duration))")
        }
        // The app's own badge bar for a real reaction, not a murmur.
        if let loud = rallies.filter(\.isLoud).max(by: { ($0.reaction ?? 0) < ($1.reaction ?? 0) }) {
            out.append("Biggest crowd reaction: after a \(spoken(loud.duration)) rally")
        }
        // A trend only when there are enough rallies for halves to mean something.
        if rallies.count >= 6 {
            let byTime = rallies.sorted { $0.start < $1.start }
            let half = byTime.count / 2
            let a = byTime[..<half].reduce(0) { $0 + $1.duration } / Double(half)
            let b = byTime[half...].reduce(0) { $0 + $1.duration } / Double(byTime.count - half)
            if b > a * 1.2 { out.append("Rallies got longer in the second half (average \(spoken(a)) → \(spoken(b)))") }
            if a > b * 1.2 { out.append("Rallies got shorter in the second half (average \(spoken(a)) → \(spoken(b)))") }
        }
        return out
    }

    /// "1 min 41 s", not "1:41": the small model read "1:41" as an hour and
    /// 41 minutes.
    static func spoken(_ s: Double) -> String {
        let t = Int(s.rounded())
        return t < 60 ? "\(t) s" : t % 60 == 0 ? "\(t / 60) min" : "\(t / 60) min \(t % 60) s"
    }

    /// The recap in the app's language, or nil when the device has no model,
    /// Apple Intelligence is off, the language is not supported, or there is
    /// nothing to say. Never throws: a missing recap is just a missing card.
    static func write(_ session: Session, lang: String) async -> String? {
        await respond(facts: facts(session), about: "\(session.sport.rawValue) match", lang: lang,
                      example: "Of this 20 min video, 3 min 5 s was real play, about 15%. Your longest rally lasted 25 s.")
    }

    /// A month of play, for the monthly reel: what the season tab already
    /// counts, said in one or two sentences.
    static func monthFacts(_ sessions: [Session], previousMonthMatches: Int) -> [String] {
        guard sessions.count >= 2 else { return [] }
        let all = sessions.flatMap { $0.segments ?? [] }
        guard !all.isEmpty else { return [] }
        var out = ["Matches this month: \(sessions.count) (previous month: \(previousMonthMatches))",
                   "Rallies: \(all.count)",
                   "Time in actual play: \(spoken(all.reduce(0) { $0 + $1.duration }))"]
        if let long = all.filter({ !$0.looksMerged }).max(by: { $0.duration < $1.duration }) {
            out.append("Longest rally of the month: \(spoken(long.duration))")
        }
        return out
    }

    static func writeMonth(_ sessions: [Session], previousMonthMatches: Int, lang: String) async -> String? {
        await respond(facts: monthFacts(sessions, previousMonthMatches: previousMonthMatches),
                      about: "month of \(Set(sessions.map(\.sport.rawValue)).sorted().joined(separator: " and ")) matches", lang: lang,
                      example: "You played 4 matches this month, one more than last month, with 37 rallies. Your longest rally lasted 50 s.")
    }

    private static func respond(facts: [String], about: String, lang: String, example: String) async -> String? {
        guard !facts.isEmpty else { return nil }
        #if canImport(FoundationModels)
        guard #available(iOS 26, *) else { return nil }
        let model = SystemLanguageModel.default
        let locale = L.locale(lang)
        guard model.availability == .available, model.supportsLocale(locale) else { return nil }
        let language = Locale(identifier: "en").localizedString(forIdentifier: locale.identifier) ?? "English"
        let lm = LanguageModelSession(model: model, instructions: """
            You write a two-sentence recap of a \(about) for the player who filmed it, \
            in \(language) only, in a polite, warm tone. In \(language) a rally is called "\(L.s("rallies", lang).lowercased())". Use only the given facts and their exact numbers. \
            Never mention scores, winners, sets, shot counts or names. No lists, numbering, emoji, hashtags or quotation marks.
            Example of the style only, in English; its facts are made up, so never repeat any of them: \(example)
            """)
        do {
            let reply = try await lm.respond(to: "Facts:\n" + facts.map { "- " + $0 }.joined(separator: "\n"))
            let text = reply.content.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : text
        } catch {
            return nil
        }
        #else
        return nil
        #endif
    }
}
