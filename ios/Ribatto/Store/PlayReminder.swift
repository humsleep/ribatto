import Foundation
import UserNotifications

/// One nudge the evening after the day the user usually plays: "got
/// yesterday's match on video?". Off by default, switched on in Settings.
/// Rescheduled every time the app goes to the background, so a match that
/// was imported in the meantime pushes it a week on rather than nagging.
enum PlayReminder {
    static let enabledKey = "rc_play_reminder"
    static let id = "play-reminder"

    /// When to ring, or nil for never. The play day is the weekday with 3 or
    /// more matches filmed in the last 8 weeks, else the latest match's
    /// weekday; an empty window means the user has stopped, so no reminder.
    /// Rings at 19:00 the next day, skipping a date that a match filmed or
    /// imported in the 36 hours before already covers.
    static func nextFire(filmed: [Date], imported: [Date], now: Date,
                         calendar: Calendar = .current) -> Date? {
        let window = filmed.filter { $0 <= now && now.timeIntervalSince($0) < 8 * 7 * 86_400 }
        guard let latest = window.max() else { return nil }
        let counts = Dictionary(grouping: window) { calendar.component(.weekday, from: $0) }.mapValues(\.count)
        let top = counts.max { $0.value < $1.value || ($0.value == $1.value && $0.key > $1.key) }
        let playDay = top.map { $0.value >= 3 ? $0.key : calendar.component(.weekday, from: latest) }
            ?? calendar.component(.weekday, from: latest)
        let ringDay = playDay % 7 + 1
        var fire = calendar.nextDate(after: now, matching: DateComponents(hour: 19, minute: 0, weekday: ringDay),
                                     matchingPolicy: .nextTime)
        let recent = filmed + imported
        while let f = fire, recent.contains(where: { $0 <= f && f.timeIntervalSince($0) < 36 * 3600 }) {
            fire = calendar.date(byAdding: .day, value: 7, to: f)
        }
        return fire
    }

    static func reschedule(_ sessions: [Session], lang: String) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard UserDefaults.standard.bool(forKey: enabledKey),
              let fire = nextFire(filmed: sessions.compactMap(\.capturedAt),
                                  imported: sessions.map(\.createdAt), now: Date()) else { return }
        let content = UNMutableNotificationContent()
        content.title = L.s("reminder_title", lang)
        content.body = L.s("reminder_body", lang)
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        center.add(UNNotificationRequest(identifier: id, content: content,
                                         trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
    }
}
