import SwiftUI
import UserNotifications

/// Language, privacy, licences and — where the law asks for it — the ad
/// consent switch. These used to hang off a globe in the library header,
/// one of four header buttons; nobody looks for a privacy page under a globe.
/// They change once, so they live one tap further away.
struct AppSettingsView: View {
    @EnvironmentObject var ads: AdsManager
    @EnvironmentObject var store: SessionStore
    @AppStorage(PlayReminder.enabledKey) private var reminder = false
    @AppStorage("rc_lang") private var lang = "en"
    @AppStorage(PoseTrack.leftHandedKey) private var leftHanded = false
    @Environment(\.dismiss) private var dismiss
    @State private var showPrivacy = false
    @State private var showLicenses = false

    var body: some View {
        NavigationStack {
            List {
                Section(L.s("language", lang)) {
                    ForEach(L.languages, id: \.code) { l in
                        Button {
                            lang = l.code
                        } label: {
                            HStack {
                                Text(l.label).foregroundStyle(.primary)
                                Spacer()
                                if lang == l.code {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Theme.accent)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .accessibilityAddTraits(lang == l.code ? .isSelected : [])
                    }
                }
                Section {
                    Picker(L.s("hand", lang), selection: $leftHanded) {
                        Text(L.s("hand_right", lang)).tag(false)
                        Text(L.s("hand_left", lang)).tag(true)
                    }
                } footer: {
                    Text(L.s("hand_footer", lang))
                }
                Section {
                    Toggle(L.s("reminder_toggle", lang), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            guard on else { PlayReminder.reschedule(store.sessions, lang: lang); return }
                            // Asked here, where the reason is on screen; a no turns the switch back off.
                            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { ok, _ in
                                Task { @MainActor in
                                    if ok { PlayReminder.reschedule(store.sessions, lang: lang) } else { reminder = false }
                                }
                            }
                        }
                } footer: {
                    Text(L.s("reminder_footer", lang))
                }
                Section {
                    // "The video never leaves the phone" is the app's main
                    // promise, so the detail behind it is readable in the app.
                    Button { showPrivacy = true } label: {
                        Label(L.s("privacy", lang), systemImage: "hand.raised")
                    }
                    // The bundled fonts ship under the OFL and Pow under MIT,
                    // which require their licences to be included.
                    Button { showLicenses = true } label: {
                        Label(L.s("licenses", lang), systemImage: "doc.text")
                    }
                    // Only where a consent regime applies; elsewhere it would
                    // be a switch that does nothing.
                    if ads.privacyOptionsRequired {
                        Button {
                            Task { await ads.presentPrivacyOptions() }
                        } label: {
                            Label(L.s("ad_privacy_options", lang), systemImage: "checkmark.shield")
                        }
                    }
                }
                .tint(.primary)
            }
            .navigationTitle(L.s("settings", lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L.s("done", lang)) { dismiss() }
                        .font(.subheadline.bold())
                }
            }
            .sheet(isPresented: $showPrivacy) { PrivacyView() }
            .sheet(isPresented: $showLicenses) { LicensesView() }
        }
        .preferredColorScheme(.dark)
    }
}
