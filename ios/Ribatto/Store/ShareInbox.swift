import AVFoundation
import Foundation
import Photos

/// The app's side of the share extension (ios/RibattoShare): videos shared
/// from Photos or Files wait in the app group's Inbox, one folder each, until
/// LibraryView imports them. Folders starting with "." are still being written.
enum ShareInbox {
    // Must match ShareViewController.group and both .entitlements files.
    static let group = "group.com.ribatto.app"

    private static var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
    }

    /// Finished hand-overs (in no particular order; sessions sort by when they were played).
    static func pending() -> [(dir: URL, file: URL)] {
        guard let inbox = container?.appendingPathComponent("Inbox", isDirectory: true) else { return [] }
        let fm = FileManager.default
        // A hand-over the extension never finished (killed mid-copy) is
        // invisible to the list below and would keep its gigabytes forever.
        let all = (try? fm.contentsOfDirectory(at: inbox, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        for dir in all where dir.lastPathComponent.hasPrefix(".in-") {
            let touched = (try? dir.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
            if let touched, touched < Date().addingTimeInterval(-3600) { try? fm.removeItem(at: dir) }
        }
        let dirs = (try? fm.contentsOfDirectory(at: inbox, includingPropertiesForKeys: nil,
                                                options: .skipsHiddenFiles)) ?? []
        return dirs.sorted { $0.lastPathComponent < $1.lastPathComponent }.compactMap { dir in
            let files = (try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil,
                                                     options: .skipsHiddenFiles)) ?? []
            guard let file = files.first else {
                try? fm.removeItem(at: dir)   // emptied by an earlier import that stopped midway
                return nil
            }
            return (dir, file)
        }
    }

    /// So the extension's few lines follow the in-app language, not only the device's.
    static func writeLanguage(_ code: String) {
        guard let url = container?.appendingPathComponent("lang") else { return }
        try? Data(code.utf8).write(to: url, options: .atomic)
    }

    /// The library video this shared copy came from, so the import can
    /// reference it instead of keeping gigabytes twice. Photos hands the
    /// share sheet a copy under the original file name; a video with that
    /// name and the same length is the source — and, when the file says when
    /// it was filmed, the same time, so a friend's IMG_1234 sent through Files
    /// is not mistaken for ours. Two candidates or none means keep the copy.
    static func libraryIdentifier(for file: URL) async -> String? {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        let movie = AVURLAsset(url: file)
        guard status == .authorized || status == .limited,
              let length = try? await movie.load(.duration).seconds,
              length.isFinite, length > 0 else { return nil }
        let filmed = try? await movie.load(.creationDate)?.load(.dateValue)
        let name = file.lastPathComponent
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "duration > %f AND duration < %f", length - 0.5, length + 0.5)
        let assets = PHAsset.fetchAssets(with: .video, options: options)
        var hits: [String] = []
        assets.enumerateObjects { asset, _, stop in
            if let filmed, let taken = asset.creationDate, abs(taken.timeIntervalSince(filmed)) > 2 { return }
            if PHAssetResource.assetResources(for: asset).contains(where: {
                $0.originalFilename.caseInsensitiveCompare(name) == .orderedSame
            }) {
                hits.append(asset.localIdentifier)
                if hits.count > 1 { stop.pointee = true }
            }
        }
        return hits.count == 1 ? hits[0] : nil
    }
}
