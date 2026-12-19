import UIKit
import UniformTypeIdentifiers
import UserNotifications

/// "Share → Ribatto" from Photos or Files. The videos are only parked in the
/// app group's Inbox; the app picks them up the next time it comes to the
/// front (LibraryView.drainShared), where it can reach Photos and run
/// detection. A share extension may not open its app, so it says to open it
/// and leaves a notification that does.
final class ShareViewController: UIViewController {
    // Must match ShareInbox in the app.
    private static let group = "group.com.ribatto.app"

    private let spinner = UIActivityIndicatorView(style: .large)
    private let label = UILabel()
    private let button = UIButton(type: .system)
    private lazy var text = Strings(lang: Self.language())

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        // Swiping the sheet away mid-copy would end the extension and drop the rest silently.
        isModalInPresentation = true
        label.text = text.saving
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.textAlignment = .center
        button.setTitle(text.done, for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.isHidden = true
        button.addAction(UIAction { [weak self] _ in
            self?.extensionContext?.completeRequest(returningItems: nil)
        }, for: .touchUpInside)
        spinner.startAnimating()
        let stack = UIStackView(arrangedSubviews: [spinner, label, button])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
        ])
        Task { await receive() }
    }

    private func receive() async {
        let providers = (extensionContext?.inputItems as? [NSExtensionItem] ?? [])
            .flatMap { $0.attachments ?? [] }
        var saved = 0
        for p in providers where await Self.park(p) { saved += 1 }
        // Before the button: "Done" ends the extension, possibly before the add lands.
        if saved > 0 { await notify() }
        spinner.stopAnimating()
        spinner.isHidden = true
        label.text = saved == 0 ? text.failed
            : saved < providers.count ? String(format: text.some, saved, providers.count) : text.saved
        button.isHidden = false
    }

    /// Moves one shared movie into Inbox/<uuid>/<original name>. Written to a
    /// dot-folder first and renamed when complete, so the app never picks up
    /// a half-copied file.
    private static func park(_ p: NSItemProvider) async -> Bool {
        guard let type = p.registeredTypeIdentifiers.first(where: {
            UTType($0)?.conforms(to: .movie) == true
        }), let inbox = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent("Inbox", isDirectory: true) else { return false }
        return await withCheckedContinuation { done in
            // The file only exists until this handler returns: move it now.
            _ = p.loadFileRepresentation(forTypeIdentifier: type) { url, _ in
                guard let url else { return done.resume(returning: false) }
                let fm = FileManager.default
                let staging = inbox.appendingPathComponent(".in-" + UUID().uuidString, isDirectory: true)
                do {
                    try fm.createDirectory(at: staging, withIntermediateDirectories: true)
                    let dest = staging.appendingPathComponent(url.lastPathComponent)
                    // A rename on the same volume; copy only if that is refused.
                    do { try fm.moveItem(at: url, to: dest) } catch { try fm.copyItem(at: url, to: dest) }
                    try fm.moveItem(at: staging, to: inbox.appendingPathComponent(UUID().uuidString, isDirectory: true))
                    done.resume(returning: true)
                } catch {
                    try? fm.removeItem(at: staging)
                    done.resume(returning: false)
                }
            }
        }
    }

    /// Tapping it opens the app, which is the one thing this sheet can't do.
    /// Only if the app was already allowed to notify: no prompt from here.
    private func notify() async {
        let center = UNUserNotificationCenter.current()
        guard await center.notificationSettings().authorizationStatus == .authorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "Ribatto"
        content.body = text.notify
        try? await center.add(UNNotificationRequest(
            identifier: "shared-" + UUID().uuidString, content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)))
    }

    /// The app's own language (written by the app into the group), else the device's.
    private static func language() -> String {
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent("lang"),
           let code = try? String(contentsOf: url, encoding: .utf8), Strings.table[code] != nil {
            return code
        }
        for preferred in Locale.preferredLanguages {
            if let code = Strings.table.keys.first(where: { preferred.hasPrefix($0) }) { return code }
        }
        return "en"
    }
}

/// The extension can't see the app's L10n, so its five lines live here (same nine languages).
private struct Strings {
    let saving, saved, failed, done, notify, some: String

    init(lang: String) {
        let t = Self.table[lang] ?? Self.table["en"]!
        (saving, saved, failed, done, notify, some) = (t[0], t[1], t[2], t[3], t[4], t[5])
    }

    static let table: [String: [String]] = [
        "en": ["Adding to Ribatto…",
               "Added. Open Ribatto and it starts finding the rallies.",
               "Couldn't add this video.", "Done",
               "Your match is in. Tap to find the rallies.",
               "Added %d of %d videos. Open Ribatto and it starts finding the rallies."],
        "ko": ["Ribatto에 담는 중…",
               "담았어요. Ribatto를 열면 바로 랠리를 찾아요.",
               "이 영상을 담지 못했어요.", "완료",
               "경기를 담았어요. 눌러서 랠리를 찾아보세요.",
               "%2$d개 중 %1$d개를 담았어요. Ribatto를 열면 바로 랠리를 찾아요."],
        "ja": ["Ribattoに追加中…",
               "追加しました。Ribattoを開くとすぐにラリーを探します。",
               "この動画を追加できませんでした。", "完了",
               "試合を追加しました。タップしてラリーを探しましょう。",
               "%2$d本中%1$d本を追加しました。Ribattoを開くとすぐにラリーを探します。"],
        "es": ["Añadiendo a Ribatto…",
               "Añadido. Abre Ribatto y empezará a buscar los puntos.",
               "No se pudo añadir este vídeo.", "Listo",
               "Tu partido ya está. Toca para buscar los puntos.",
               "Se añadieron %d de %d vídeos. Abre Ribatto y empezará a buscar los puntos."],
        "pt": ["Adicionando ao Ribatto…",
               "Adicionado. Abra o Ribatto e ele começa a achar os pontos.",
               "Não foi possível adicionar este vídeo.", "OK",
               "Sua partida chegou. Toque para achar os pontos.",
               "%d de %d vídeos adicionados. Abra o Ribatto e ele começa a achar os pontos."],
        "de": ["Wird zu Ribatto hinzugefügt…",
               "Hinzugefügt. Öffne Ribatto, dann sucht es die Ballwechsel.",
               "Dieses Video konnte nicht hinzugefügt werden.", "Fertig",
               "Dein Match ist da. Tippe, um die Ballwechsel zu finden.",
               "%d von %d Videos hinzugefügt. Öffne Ribatto, dann sucht es die Ballwechsel."],
        "fr": ["Ajout à Ribatto…",
               "Ajouté. Ouvrez Ribatto et il trouve les échanges.",
               "Impossible d’ajouter cette vidéo.", "OK",
               "Votre match est là. Touchez pour trouver les échanges.",
               "%d vidéos sur %d ajoutées. Ouvrez Ribatto et il trouve les échanges."],
        "it": ["Aggiunta a Ribatto…",
               "Aggiunto. Apri Ribatto e inizia a trovare gli scambi.",
               "Impossibile aggiungere questo video.", "Fine",
               "La tua partita è arrivata. Tocca per trovare gli scambi.",
               "Aggiunti %d video su %d. Apri Ribatto e inizia a trovare gli scambi."],
        "zh-Hans": ["正在添加到 Ribatto…",
                    "已添加。打开 Ribatto 即可开始查找回合。",
                    "无法添加此视频。", "完成",
                    "比赛已添加。轻点开始查找回合。",
               "已添加 %2$d 个视频中的 %1$d 个。打开 Ribatto 即可开始查找回合。"],
    ]
}
